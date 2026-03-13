data "aws_iam_policy_document" "sqs_queue_policy" {
  dynamic "statement" {
    for_each = length(var.sqs_send_message_allowed_s3_buckets) > 0 ? { "create" = "true" } : {}
    content {
      effect = "Allow"
      principals {
        type        = "*"
        identifiers = ["*"]
      }
      actions = [
        "sqs:SendMessage",
        "sqs:GetQueueUrl"
      ]
      resources = [aws_sqs_queue.this.arn]
      condition {
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values   = formatlist("arn:aws:s3:::%s", var.sqs_send_message_allowed_s3_buckets)
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.sqs_send_message_eventbridge_arns) > 0 ? { "create" = "true" } : {}
    content {
      effect = "Allow"
      principals {
        type        = "Service"
        identifiers = ["events.amazonaws.com"]
      }
      actions = [
        "sqs:SendMessage"
      ]
      resources = [aws_sqs_queue.this.arn]
      condition {
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values   = var.sqs_send_message_eventbridge_arns
      }
    }
  }
}

data "aws_iam_policy_document" "sqs_redrive_allow_policy" {
  statement {
    effect = "Allow"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["sqs:SendMessage"]
    resources = aws_sqs_queue.dlq[*].arn
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sqs_queue.this.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "this" {
  depends_on = [aws_sqs_queue.this]
  queue_url  = aws_sqs_queue.this.id
  policy     = var.queue_policy != "" ? replace(var.queue_policy, "AWS_SQS_ARN", aws_sqs_queue.this.arn) : data.aws_iam_policy_document.sqs_queue_policy.json
}

resource "aws_sqs_queue_policy" "sqs_dlq_policy" {
  count     = var.create_dlq ? 1 : 0
  queue_url = aws_sqs_queue.dlq[0].id
  policy    = data.aws_iam_policy_document.sqs_redrive_allow_policy.json
}