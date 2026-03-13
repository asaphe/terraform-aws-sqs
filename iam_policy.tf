data "aws_iam_policy_document" "sqs_read_policy" {
  statement {
    effect = "Allow"
    actions = [
      "sqs:ChangeMessageVisibilityBatch",
      "sqs:ChangeMessageVisibility",
      "sqs:GetQueueAttributes",
      "sqs:GetQueueUrl",
      "sqs:ListDeadLetterSourceQueues",
      "sqs:ListQueueTags",
      "sqs:ReceiveMessage",
      "sqs:SetQueueAttributes"
    ]
    resources = [aws_sqs_queue.this.arn]
  }
}

resource "aws_iam_policy" "sqs_read" {
  name   = "${local.name}-read"
  policy = data.aws_iam_policy_document.sqs_read_policy.json
}

data "aws_iam_policy_document" "sqs_write_policy" {
  statement {
    effect = "Allow"
    actions = [
      "sqs:ChangeMessageVisibility",
      "sqs:ChangeMessageVisibilityBatch",
      "sqs:CreateQueue",
      "sqs:DeleteMessage",
      "sqs:DeleteMessageBatch",
      "sqs:SendMessage",
      "sqs:SendMessageBatch",
      "sqs:SetQueueAttributes"
    ]
    resources = [aws_sqs_queue.this.arn]
  }
}

resource "aws_iam_policy" "sqs_write" {
  name   = "${local.name}-write"
  policy = data.aws_iam_policy_document.sqs_write_policy.json
}