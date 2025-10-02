import json
import boto3
import os
import datetime
from zoneinfo import ZoneInfo
from botocore.exceptions import ClientError
from boto3.dynamodb.conditions import Key
import logging

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['DYNAMODB_TABLE'])


logger = logging.getLogger()
logger.setLevel(logging.INFO)


def add_entry(event, context):
    body = json.loads(event["body"])
    room = body.get("room_name")
    date = body.get("duty_date")
    cleaned_by = body.get("cleaned_by")

    def exceeded_deadline(current, tolerancedDelayInDays, date_str):
        year, month, day = map(int, date_str.split('-'))
        deadline = datetime.datetime(
            year=year, month=month, day=day, hour=1, tzinfo=current.tzinfo)
        deadline = deadline + datetime.timedelta(days=1)
        current_tolerance = current - \
            datetime.timedelta(days=tolerancedDelayInDays)
        return current_tolerance >= deadline

    # Get the current time with timezone info
    current_time = datetime.datetime.now(tz=ZoneInfo("Europe/Berlin"))
    timestamp_str = current_time.strftime(
        '%Y-%m-%d %H:%M:%S')  # For seconds precision

    logger.info(f'Current time: {current_time}; Date: {date}')

    if (exceeded_deadline(current_time, 2, date)):
        logger.info(f'The deadline was exceeded')
        return {
            "statusCode": 403,
            "body": json.dumps(f"Trying to add a cleaner after the deadline: {date}")
        }
    else:
        logger.info(f'The deadline is perfect')

    try:
        table.put_item(
            Item={
                "room_name": room,
                "duty_date": date,
                "cleaned_by": cleaned_by,
                "created_at": timestamp_str
            }
        )
        return {
            "statusCode": 200,
            "body": json.dumps(f"Successfully added entry for {room} on {date} cleaned by {cleaned_by}")
        }
    except ClientError as e:
        return {
            "statusCode": 500,
            "body": json.dumps(f"Error adding entry: {str(e)}")
        }


def delete_entry(event, context):
    body = json.loads(event["body"])
    room = body.get("room_name")
    date = body.get("duty_date")

    try:
        table.delete_item(
            Key={
                "room_name": room,
                "duty_date": date
            }
        )
        return {
            "statusCode": 200,
            "body": json.dumps(f"Successfully deleted entry for {room} on {date}")
        }
    except ClientError as e:
        return {
            "statusCode": 500,
            "body": json.dumps(f"Error deleting entry: {str(e)}")
        }


def get_entries(event, context):
    room = event["queryStringParameters"].get("room_name")
    date = event["queryStringParameters"].get("duty_date")

    try:
        if room is None:
            response = table.query(
                KeyConditionExpression=Key("duty_date").eq(date)
            )
        else:
            response = table.query(
                KeyConditionExpression=Key("room_name").eq(
                    room) & Key("duty_date").eq(date)
            )

        items = response.get("Items", [])

        return {
            "statusCode": 200,
            "body": json.dumps(items)
        }
    except ClientError as e:
        return {
            "statusCode": 500,
            "body": json.dumps(f"Error fetching entries: {str(e)}")
        }


def get_metadata(event, context):
    s3 = boto3.client('s3')
    bucket = os.environ['METADATA_BUCKET']
    key = os.environ['METADATA_OBJECT_KEY']
    response = s3.get_object(Bucket=bucket, Key=key)
    content = response['Body'].read().decode('utf-8')
    return {
        "statusCode": 200,
        "body": content
    }


def distribute_task(event, context):
    action = event.get('rawPath')
    if action == "/api/add_entry":
        return add_entry(event, context)
    elif action == "/api/delete_entry":
        return delete_entry(event, context)
    elif action == '/api/entries':
        return get_entries(event, context)
    elif action == '/api/metadata':
        return get_metadata(event, context)
    else:
        return {"statusCode": 400, "body": "Invalid action"}
