# API Gateway Outputs
output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = aws_apigatewayv2_stage.task_api_stage.invoke_url
}

output "api_id" {
  description = "API Gateway ID"
  value       = aws_apigatewayv2_api.task_api.id
}

# DynamoDB Outputs
output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.tasks_table.name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  value       = aws_dynamodb_table.tasks_table.arn
}

# Lambda Function Outputs
output "lambda_create_task_arn" {
  description = "Create Task Lambda function ARN"
  value       = aws_lambda_function.create_task.arn
}

output "lambda_get_tasks_arn" {
  description = "Get Tasks Lambda function ARN"
  value       = aws_lambda_function.get_tasks.arn
}

output "lambda_update_task_arn" {
  description = "Update Task Lambda function ARN"
  value       = aws_lambda_function.update_task.arn
}

output "lambda_delete_task_arn" {
  description = "Delete Task Lambda function ARN"
  value       = aws_lambda_function.delete_task.arn
}

# IAM Role Output
output "lambda_role_arn" {
  description = "Lambda IAM role ARN"
  value       = aws_iam_role.lambda_role.arn
}

# Example API Endpoints
output "api_endpoints" {
  description = "Available API endpoints"
  value = {
    create_task = "POST ${aws_apigatewayv2_stage.task_api_stage.invoke_url}/tasks"
    get_tasks   = "GET ${aws_apigatewayv2_stage.task_api_stage.invoke_url}/tasks"
    get_task    = "GET ${aws_apigatewayv2_stage.task_api_stage.invoke_url}/tasks/{task_id}"
    update_task = "PUT ${aws_apigatewayv2_stage.task_api_stage.invoke_url}/tasks/{task_id}"
    delete_task = "DELETE ${aws_apigatewayv2_stage.task_api_stage.invoke_url}/tasks/{task_id}"
  }
}
