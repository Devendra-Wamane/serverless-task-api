# API Gateway HTTP API
resource "aws_apigatewayv2_api" "task_api" {
  name          = "${var.project_name}-api"
  protocol_type = "HTTP"
  description   = "Serverless Task API"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    allow_headers = ["Content-Type", "Authorization", "X-Amz-Date", "X-Api-Key"]
    max_age       = 300
  }
}

# API Gateway Stage
resource "aws_apigatewayv2_stage" "task_api_stage" {
  api_id      = aws_apigatewayv2_api.task_api.id
  name        = var.environment
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_logs.arn
    format = jsonencode({
      requestId         = "$context.requestId"
      ip                = "$context.identity.sourceIp"
      requestTime       = "$context.requestTime"
      httpMethod        = "$context.httpMethod"
      routeKey          = "$context.routeKey"
      status            = "$context.status"
      protocol          = "$context.protocol"
      responseLength    = "$context.responseLength"
      integrationError  = "$context.integrationErrorMessage"
    })
  }
}

# CloudWatch Log Group for API Gateway
resource "aws_cloudwatch_log_group" "api_gateway_logs" {
  name              = "/aws/apigateway/${var.project_name}"
  retention_in_days = 14
}

# Integration - Create Task
resource "aws_apigatewayv2_integration" "create_task_integration" {
  api_id                 = aws_apigatewayv2_api.task_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.create_task.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Integration - Get Tasks
resource "aws_apigatewayv2_integration" "get_tasks_integration" {
  api_id                 = aws_apigatewayv2_api.task_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.get_tasks.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Integration - Update Task
resource "aws_apigatewayv2_integration" "update_task_integration" {
  api_id                 = aws_apigatewayv2_api.task_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.update_task.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Integration - Delete Task
resource "aws_apigatewayv2_integration" "delete_task_integration" {
  api_id                 = aws_apigatewayv2_api.task_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.delete_task.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Route - Create Task (POST /tasks)
resource "aws_apigatewayv2_route" "create_task_route" {
  api_id    = aws_apigatewayv2_api.task_api.id
  route_key = "POST /tasks"
  target    = "integrations/${aws_apigatewayv2_integration.create_task_integration.id}"
}

# Route - Get All Tasks (GET /tasks)
resource "aws_apigatewayv2_route" "get_tasks_route" {
  api_id    = aws_apigatewayv2_api.task_api.id
  route_key = "GET /tasks"
  target    = "integrations/${aws_apigatewayv2_integration.get_tasks_integration.id}"
}

# Route - Get Single Task (GET /tasks/{task_id})
resource "aws_apigatewayv2_route" "get_task_route" {
  api_id    = aws_apigatewayv2_api.task_api.id
  route_key = "GET /tasks/{task_id}"
  target    = "integrations/${aws_apigatewayv2_integration.get_tasks_integration.id}"
}

# Route - Update Task (PUT /tasks/{task_id})
resource "aws_apigatewayv2_route" "update_task_route" {
  api_id    = aws_apigatewayv2_api.task_api.id
  route_key = "PUT /tasks/{task_id}"
  target    = "integrations/${aws_apigatewayv2_integration.update_task_integration.id}"
}

# Route - Delete Task (DELETE /tasks/{task_id})
resource "aws_apigatewayv2_route" "delete_task_route" {
  api_id    = aws_apigatewayv2_api.task_api.id
  route_key = "DELETE /tasks/{task_id}"
  target    = "integrations/${aws_apigatewayv2_integration.delete_task_integration.id}"
}
