# terraform-aws-sqs

A Terraform module for creating AWS SQS queues with IAM policies for read/write access, optional dead-letter queue (DLQ), queue policies for S3 and EventBridge integration, and FIFO support.

## Features

- Standard and FIFO queue support
- Optional dead-letter queue (DLQ) with redrive policy
- IAM policies for read and write access (created automatically)
- Queue policies for S3 bucket notifications and EventBridge
- Custom queue policy support
- Configurable message retention, visibility timeout, and delay
- Full tagging support

## Usage

### Minimal Setup

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name = "my-queue"
}
```

### With Dead-Letter Queue

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name = "my-queue"
  create_dlq = true
}
```

### FIFO Queue

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name                  = "my-queue"
  fifo_queue                  = true
  content_based_deduplication = true
}
```

### Custom Policy

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name   = "my-queue"
  queue_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Action    = ["sqs:SendMessage"],
      Resource  = "AWS_SQS_ARN",
      Principal = { AWS = "*" }
    }]
  })
}
```

### Custom Policy using iam_policy_document

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name   = "my-queue"
  queue_policy = data.aws_iam_policy_document.queue_policy.json
}

data "aws_iam_policy_document" "queue_policy" {
  version = "2012-10-17"
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com", "sqs.amazonaws.com"]
    }
    actions   = ["sqs:SendMessage"]
    resources = ["AWS_SQS_ARN"]
  }
}
```

### Allow EventBridge

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name                        = "my-queue"
  sqs_send_message_eventbridge_arns = ["arn:aws:events:us-east-1:123456789012:event-bus/default"]
}
```

### Allow S3 Buckets to Send Messages

```hcl
module "sqs" {
  source = "github.com/asaphe/terraform-aws-sqs?ref=v1.0.0"

  queue_name                          = "my-queue"
  sqs_send_message_allowed_s3_buckets = ["my-bucket"]
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.7 |
| aws | >= 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| queue_name | The name of the SQS queue | `string` | - | yes |
| fifo_queue | Whether the queue is FIFO | `bool` | `false` | no |
| content_based_deduplication | Enables content-based deduplication for FIFO queues | `bool` | `false` | no |
| message_retention_seconds | Time in seconds that SQS retains a message | `number` | `345600` | no |
| delay_seconds | Time in seconds that delivery of all messages is delayed | `number` | `0` | no |
| max_message_size | Maximum message size in bytes | `number` | `262144` | no |
| receive_wait_time_seconds | Time for which a ReceiveMessage call waits (long polling) | `number` | `0` | no |
| visibility_timeout_seconds | Visibility timeout for the queue | `number` | `30` | no |
| create_dlq | Whether to create a dead-letter queue | `bool` | `false` | no |
| max_receive_count | Number of receives before moving to DLQ | `number` | `5` | no |
| queue_policy | Custom IAM policy for the queue (JSON string) | `string` | `""` | no |
| sqs_send_message_allowed_s3_buckets | S3 bucket ARNs allowed to send messages | `list(string)` | `[]` | no |
| sqs_send_message_eventbridge_arns | EventBridge ARNs allowed to send messages | `list(string)` | `[]` | no |
| tags | A map of tags to assign to the queue | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| name | The name of the SQS queue |
| id | The URL of the SQS queue |
| arn | The ARN of the SQS queue |
| dlq_arn | The ARN of the DLQ (null if not created) |
| read_policy_arn | The ARN of the IAM read policy |
| write_policy_arn | The ARN of the IAM write policy |

## Resources Created

| Resource | File | Description |
|----------|------|-------------|
| `aws_sqs_queue.this` | main.tf | The SQS queue |
| `aws_sqs_queue.dlq` | main.tf | Dead-letter queue (conditional) |
| `aws_sqs_queue_redrive_policy` | main.tf | Redrive policy linking queue to DLQ (conditional) |
| `aws_iam_policy.sqs_read` | iam_policy.tf | IAM policy for queue read access |
| `aws_iam_policy.sqs_write` | iam_policy.tf | IAM policy for queue write access |
| `aws_sqs_queue_policy.this` | queue_policy.tf | Queue resource policy |
| `aws_sqs_queue_policy.sqs_dlq_policy` | queue_policy.tf | DLQ resource policy (conditional) |

## License

Apache 2.0 - See [LICENSE](LICENSE) for details.
