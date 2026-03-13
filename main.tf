locals {
  fifo_suffix = var.fifo_queue ? ".fifo" : ""
  name        = "${var.queue_name}${local.fifo_suffix}"
  name_dlq    = "${var.queue_name}-dlq${local.fifo_suffix}"
}

resource "aws_sqs_queue" "this" {
  name                        = local.name
  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  deduplication_scope         = var.fifo_queue ? "queue" : null
  fifo_throughput_limit       = var.fifo_queue ? "perQueue" : null

  message_retention_seconds  = var.message_retention_seconds
  delay_seconds              = var.delay_seconds
  max_message_size           = var.max_message_size
  receive_wait_time_seconds  = var.receive_wait_time_seconds
  visibility_timeout_seconds = var.visibility_timeout_seconds

  tags = merge(var.tags, {
    "Component" = "SQS"
    "Name"      = local.name
  })
}

resource "aws_sqs_queue" "dlq" {
  count = var.create_dlq ? 1 : 0

  name                        = local.name_dlq
  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.content_based_deduplication
  deduplication_scope         = var.fifo_queue ? "queue" : null
  fifo_throughput_limit       = var.fifo_queue ? "perQueue" : null

  tags = merge(var.tags, {
    "Component" = "SQS"
    "Name"      = local.name_dlq
  })
}

resource "aws_sqs_queue_redrive_policy" "sqs_redrive_policy" {
  count     = var.create_dlq ? 1 : 0
  queue_url = aws_sqs_queue.this.id
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[count.index].arn,
    maxReceiveCount     = var.max_receive_count
  })
}