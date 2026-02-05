import json
import boto3
import os
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['TABLE_NAME'])


def lambda_handler(event, context):
    """
    Get tasks from DynamoDB.
    
    - GET /tasks - Returns all tasks
    - GET /tasks/{task_id} - Returns a specific task
    - GET /tasks?status=pending - Returns tasks filtered by status
    """
    try:
        # Check for path parameters (single task)
        path_parameters = event.get('pathParameters') or {}
        task_id = path_parameters.get('task_id')
        
        # Check for query parameters (filter by status)
        query_parameters = event.get('queryStringParameters') or {}
        status_filter = query_parameters.get('status')
        
        if task_id:
            # Get single task
            response = table.get_item(Key={'task_id': task_id})
            
            if 'Item' not in response:
                return {
                    'statusCode': 404,
                    'headers': {
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*'
                    },
                    'body': json.dumps({
                        'error': f'Task with id {task_id} not found'
                    })
                }
            
            return {
                'statusCode': 200,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'task': response['Item']
                })
            }
        
        elif status_filter:
            # Query tasks by status using GSI
            response = table.query(
                IndexName='status-index',
                KeyConditionExpression=Key('status').eq(status_filter)
            )
            tasks = response.get('Items', [])
            
        else:
            # Get all tasks
            response = table.scan()
            tasks = response.get('Items', [])
            
            # Handle pagination for large datasets
            while 'LastEvaluatedKey' in response:
                response = table.scan(
                    ExclusiveStartKey=response['LastEvaluatedKey']
                )
                tasks.extend(response.get('Items', []))
        
        # Sort tasks by created_at (newest first)
        tasks.sort(key=lambda x: x.get('created_at', ''), reverse=True)
        
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'tasks': tasks,
                'count': len(tasks)
            })
        }
        
    except Exception as e:
        print(f"Error getting tasks: {str(e)}")
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'error': 'Internal server error',
                'details': str(e)
            })
        }
