resource "aws_sqs_queue" "queue" {
  count = length(var.queue_tuples)

  name                      = format("%s_%s", var.env, var.queue_tuples[count.index][0])
  message_retention_seconds = 1209600
  delay_seconds = var.queue_tuples[count.index][1]
  tags = local.common_tags
}

