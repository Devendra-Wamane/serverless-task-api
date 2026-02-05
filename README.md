# Serverless Task API

A fully serverless REST API for task management built with AWS Lambda, API Gateway, and DynamoDB using Terraform for infrastructure as code.

## Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   API Gateway   │────▶│  AWS Lambda     │────▶│   DynamoDB      │
│   (HTTP API)    │     │  (Python 3.11)  │     │   (Tasks Table) │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

## Project Structure

```
serverless-task-api/
│
├── terraform/
│   ├── provider.tf      # AWS provider and variables
│   ├── iam.tf           # IAM roles and policies
│   ├── lambda.tf        # Lambda function definitions
│   ├── api_gateway.tf   # API Gateway configuration
│   ├── dynamodb.tf      # DynamoDB table
│   └── outputs.tf       # Terraform outputs
│
├── lambda/
│   ├── create_task.py   # POST /tasks
│   ├── get_tasks.py     # GET /tasks, GET /tasks/{id}
│   ├── update_task.py   # PUT /tasks/{id}
│   └── delete_task.py   # DELETE /tasks/{id}
│
└── README.md
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0.0
- Python 3.11 (for local testing)

## Deployment

### 1. Initialize Terraform

```bash
cd terraform
terraform init
```

### 2. Review the deployment plan

```bash
terraform plan
```

### 3. Deploy the infrastructure

```bash
terraform apply
```

### 4. Note the outputs

After deployment, Terraform will output:
- `api_endpoint` - The base URL for your API
- `api_endpoints` - All available API endpoints

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /tasks | Create a new task |
| GET | /tasks | Get all tasks |
| GET | /tasks?status={status} | Get tasks filtered by status |
| GET | /tasks/{task_id} | Get a specific task |
| PUT | /tasks/{task_id} | Update a task |
| DELETE | /tasks/{task_id} | Delete a task |

## Usage Examples

### Create a Task

```bash
curl -X POST ${API_ENDPOINT}/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Complete project documentation",
    "description": "Write comprehensive README and API docs",
    "status": "pending"
  }'
```

### Get All Tasks

```bash
curl ${API_ENDPOINT}/tasks
```

### Get Tasks by Status

```bash
curl "${API_ENDPOINT}/tasks?status=pending"
```

### Get a Specific Task

```bash
curl ${API_ENDPOINT}/tasks/{task_id}
```

### Update a Task

```bash
curl -X PUT ${API_ENDPOINT}/tasks/{task_id} \
  -H "Content-Type: application/json" \
  -d '{
    "status": "completed"
  }'
```

### Delete a Task

```bash
curl -X DELETE ${API_ENDPOINT}/tasks/{task_id}
```

## Task Schema

```json
{
  "task_id": "uuid",
  "title": "string (required)",
  "description": "string (optional)",
  "status": "string (default: 'pending')",
  "created_at": "ISO 8601 timestamp",
  "updated_at": "ISO 8601 timestamp"
}
```

## Configuration

### Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region for resources | `us-east-1` |
| `environment` | Environment name | `dev` |
| `project_name` | Project name for resource naming | `serverless-task-api` |

### Customization

To customize the deployment, create a `terraform.tfvars` file:

```hcl
aws_region   = "us-west-2"
environment  = "prod"
project_name = "my-task-api"
```

## Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

## Cost Considerations

This serverless architecture uses pay-per-use pricing:

- **Lambda**: Free tier includes 1M requests/month
- **API Gateway**: Free tier includes 1M API calls/month
- **DynamoDB**: Pay-per-request mode, free tier includes 25 GB storage

## Security Features

- IAM roles with least privilege access
- CORS configuration for cross-origin requests
- CloudWatch logging for all Lambda functions and API Gateway
- No hardcoded credentials

## Monitoring

All Lambda functions and API Gateway are configured with CloudWatch logging:

- Lambda logs: `/aws/lambda/serverless-task-api-*`
- API Gateway logs: `/aws/apigateway/serverless-task-api`

## License

MIT License
