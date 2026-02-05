import json
import boto3
import os

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['TABLE_NAME'])


def lambda_handler(event, context):
    """
    Delete a task from DynamoDB.
    
    DELETE /tasks/{task_id}
    """
    try:
        # Get task_id from path parameters
        path_parameters = event.get('pathParameters') or {}
        task_id = path_parameters.get('task_id')
        
        if not task_id:
            return {
                'statusCode': 400,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'error': 'Missing task_id in path'
                })
            }
        
        # Check if task exists before deleting
        existing_task = table.get_item(Key={'task_id': task_id})
        if 'Item' not in existing_task:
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
        
        # Delete the task
        table.delete_item(Key={'task_id': task_id})
        
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'message': f'Task {task_id} deleted successfully'
            })
        }
        
    except Exception as e:
        print(f"Error deleting task: {str(e)}")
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
