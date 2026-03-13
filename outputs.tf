output "name" {
  description = "The Name of the SQS queue."
  value       = aws_sqs_queue.this.name
}

output "id" {
  description = "The ID of the created SQS queue."
  value       = aws_sqs_queue.this.id
}

output "arn" {
  description = "The ARN of the created SQS queue."
  value       = aws_sqs_queue.this.arn
}

output "dlq_arn" {
  description = "The ARN of the created DLQ (if enabled)."
  value       = var.create_dlq ? aws_sqs_queue.dlq[0].arn : null
}

output "read_policy_arn" {
  description = "The ARN of the IAM policy for reading from the queue."
  value       = aws_iam_policy.sqs_read.arn
}

output "write_policy_arn" {
  description = "The ARN of the IAM policy for writing to the queue."
  value       = aws_iam_policy.sqs_write.arn
}