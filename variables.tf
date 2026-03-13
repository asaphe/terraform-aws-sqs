variable "fifo_queue" {
  description = "Whether the queue is FIFO."
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Enables content-based deduplication for FIFO queues."
  type        = bool
  default     = false
}

variable "queue_name" {
  description = "The name of the SQS queue"
  type        = string
}

variable "message_retention_seconds" {
  description = "The length of time, in seconds, that Amazon SQS retains a message."
  type        = number
  default     = 345600
}

variable "delay_seconds" {
  description = "The time in seconds that the delivery of all messages in the queue is delayed."
  type        = number
  default     = 0
}

variable "max_message_size" {
  description = "The maximum message size in bytes."
  type        = number
  default     = 262144
}

variable "receive_wait_time_seconds" {
  description = "The time for which a ReceiveMessage call will wait for a message to arrive (long polling)."
  type        = number
  default     = 0
}

variable "visibility_timeout_seconds" {
  description = "The visibility timeout for the queue."
  type        = number
  default     = 30
}

variable "create_dlq" {
  description = "Whether to create a dead-letter queue (DLQ)."
  type        = bool
  default     = false
}

variable "max_receive_count" {
  description = "The number of times a message can be received before being moved to the dead-letter queue."
  type        = number
  default     = 5
}

variable "queue_policy" {
  description = "Custom IAM policy for the SQS queue. If empty, a default policy will be created."
  type        = string
  default     = ""
}

variable "sqs_send_message_allowed_s3_buckets" {
  description = "List of S3 bucket ARNs that are allowed to send messages to the queue."
  type        = list(string)
  default     = []
}

variable "sqs_send_message_eventbridge_arns" {
  description = "List of EventBridge ARNs that are allowed to send messages to the queue."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "A map of tags to assign to the queue."
  type        = map(string)
  default     = {}
}