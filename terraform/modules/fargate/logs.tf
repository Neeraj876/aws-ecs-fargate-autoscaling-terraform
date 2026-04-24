resource "aws_cloudwatch_log_group" "fargate-task-log-group" {
  name              = "${var.env}-${var.app_name}-log-group"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_stream" "fargate-task-log-stream" {
  name           = "${var.env}-${var.app_name}-log-stream"
  log_group_name = aws_cloudwatch_log_group.fargate-task-log-group.name
}