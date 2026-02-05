# Archive Lambda function code
data "archive_file" "create_task_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/create_task.py"
  output_path = "${path.module}/zip/create_task.zip"
}

data "archive_file" "get_tasks_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/get_tasks.py"
  output_path = "${path.module}/zip/get_tasks.zip"
}

data "archive_file" "update_task_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/update_task.py"
  output_path = "${path.module}/zip/update_task.zip"
}

data "archive_file" "delete_task_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/delete_task.py"
  output_path = "${path.module}/zip/delete_task.zip"
}

# CloudWatch Log Groups for Lambda Functions
resource "aws_cloudwatch_log_group" "create_task_logs" {
  name              = "/aws/lambda/${var.project_name}-create-task"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "get_tasks_logs" {
  name              = "/aws/lambda/${var.project_name}-get-tasks"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "update_task_logs" {
  name              = "/aws/lambda/${var.project_name}-update-task"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "delete_task_logs" {
  name              = "/aws/lambda/${var.project_name}-delete-task"
  retention_in_days = 14
}

# Lambda Function - Create Task
resource "aws_lambda_function" "create_task" {
  filename         = data.archive_file.create_task_zip.output_path
  function_name    = "${var.project_name}-create-task"
  role             = aws_iam_role.lambda_role.arn
  handler          = "create_task.lambda_handler"
  source_code_hash = data.archive_file.create_task_zip.output_base64sha256
  runtime          = "python3.11"
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.tasks_table.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_dynamodb_attachment,
    aws_iam_role_policy_attachment.lambda_logging_attachment,
    aws_cloudwatch_log_group.create_task_logs
  ]
}

# Lambda Function - Get Tasks
resource "aws_lambda_function" "get_tasks" {
  filename         = data.archive_file.get_tasks_zip.output_path
  function_name    = "${var.project_name}-get-tasks"
  role             = aws_iam_role.lambda_role.arn
  handler          = "get_tasks.lambda_handler"
  source_code_hash = data.archive_file.get_tasks_zip.output_base64sha256
  runtime          = "python3.11"
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.tasks_table.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_dynamodb_attachment,
    aws_iam_role_policy_attachment.lambda_logging_attachment,
    aws_cloudwatch_log_group.get_tasks_logs
  ]
}

# Lambda Function - Update Task
resource "aws_lambda_function" "update_task" {
  filename         = data.archive_file.update_task_zip.output_path
  function_name    = "${var.project_name}-update-task"
  role             = aws_iam_role.lambda_role.arn
  handler          = "update_task.lambda_handler"
  source_code_hash = data.archive_file.update_task_zip.output_base64sha256
  runtime          = "python3.11"
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.tasks_table.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_dynamodb_attachment,
    aws_iam_role_policy_attachment.lambda_logging_attachment,
    aws_cloudwatch_log_group.update_task_logs
  ]
}

# Lambda Function - Delete Task
resource "aws_lambda_function" "delete_task" {
  filename         = data.archive_file.delete_task_zip.output_path
  function_name    = "${var.project_name}-delete-task"
  role             = aws_iam_role.lambda_role.arn
  handler          = "delete_task.lambda_handler"
  source_code_hash = data.archive_file.delete_task_zip.output_base64sha256
  runtime          = "python3.11"
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.tasks_table.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_dynamodb_attachment,
    aws_iam_role_policy_attachment.lambda_logging_attachment,
    aws_cloudwatch_log_group.delete_task_logs
  ]
}

# Lambda Permissions for API Gateway
resource "aws_lambda_permission" "create_task_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.create_task.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.task_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "get_tasks_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_tasks.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.task_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "update_task_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.update_task.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.task_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "delete_task_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.delete_task.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.task_api.execution_arn}/*/*"
}
