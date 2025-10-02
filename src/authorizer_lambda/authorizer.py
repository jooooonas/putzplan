import json
import os
import boto3
from botocore.exceptions import ClientError

# Initialize Secrets Manager client
secrets_client = boto3.client('secretsmanager')

def get_secret():
    """Retrieve the API secret from Secrets Manager"""
    secret_name = os.environ['SECRET_NAME']
    
    try:
        response = secrets_client.get_secret_value(SecretId=secret_name)
        return response['SecretString']
    except ClientError as e:
        print(f"Error retrieving secret: {e}")
        raise e

def lambda_handler(event, context):
    """
    Lambda authorizer for API Gateway
    Validates X-API-Key header against secret stored in Secrets Manager
    """
    
    print(f"Authorizer event: {json.dumps(event)}")
    
    # Extract the API key from headers
    headers = event.get('headers', {})
    api_key = headers.get('x-api-key') or headers.get('X-API-Key')
    
    if not api_key:
        print("No API key provided")
        return {
            'isAuthorized': False
        }
    
    # Get the secret from Secrets Manager
    try:
        expected_key = get_secret()
    except Exception as e:
        print(f"Failed to retrieve secret: {e}")
        return {
            'isAuthorized': False
        }
    
    # Compare the provided key with the expected key
    is_authorized = api_key == expected_key
    
    print(f"Authorization result: {is_authorized}")
    
    return {
        'isAuthorized': is_authorized
    }