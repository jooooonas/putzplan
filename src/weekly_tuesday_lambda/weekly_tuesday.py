import json
import boto3
import os
import logging
from botocore.exceptions import ClientError
from boto3.dynamodb.conditions import Key
from datetime import date, timedelta, datetime


logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client('s3')
dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['DYNAMODB_TABLE'])

def get_most_recent_sunday():
    today = date.today()
    days_since_sunday = today.weekday() + 1  # Monday is 0, Sunday is 6 → +1
    if days_since_sunday == 7:
        days_since_sunday = 0  # Today is Sunday
    most_recent_sunday = today - timedelta(days=days_since_sunday)
    return most_recent_sunday.strftime('%Y-%m-%d')

def get_cleaners_for_date(cleaners, start_date_str, rooms):
    today = date.today()
    start_date = datetime.strptime(start_date_str, '%Y-%m-%d').date()
    count_weeks = (today - start_date).days // 7
    rotation_id = count_weeks % len(cleaners)
    rotated_cleaners = cleaners[rotation_id:] + cleaners[:rotation_id]
    assignment = rotated_cleaners[:len(rooms)]
    return {room: assignment[idx] for idx, room in enumerate(rooms)}


def lambda_handler(event, context):
    bucket = os.environ['METADATA_BUCKET']
    key = os.environ['METADATA_OBJECT_KEY']
    logger.info(f'bucket: {bucket}, key: {key}')
    
    # Read JSON file from S3
    response = s3.get_object(Bucket=bucket, Key=key)
    content = response['Body'].read().decode('utf-8')
    metadata = json.loads(content)
    logger.info(f'data: {metadata}')
    
    
    date = get_most_recent_sunday()
    assignment = get_cleaners_for_date(metadata['cleaners'], metadata['startOfPutzplanDate'], metadata['rooms'])
    response = table.query(
                KeyConditionExpression=Key('duty_date').eq(date)
            )
    items = response.get('Items', [])
    logger.info(f'Returned items from dynamo: {json.dumps(items)}')
    
    completed_duty = []
    
    for entry in items:
        completed_duty.append(entry['cleaned_by'])
        del assignment[entry['room_name']]
    for name in completed_duty:
        metadata['hits'][name] += 1
    for name in assignment.values():
        metadata['misses'][name] += 1
        
    logger.info(f'updated metadata: {metadata}')
    logger.info('Writing weekly results to json file...')
    
    s3.put_object(
        Bucket=bucket,
        Key=key,
        Body=json.dumps(metadata),
        ContentType='application/json'
    )
    return {'statusCode': 200}