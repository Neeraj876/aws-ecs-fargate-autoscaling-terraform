resource "aws_iam_role" "ecs_task_role" {
  name               = "fargate-ecs-task-role"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_policy.json
}

data "aws_iam_policy_document" "ecs_task_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "ecs_exec_policy" {
  name   = "ecs-exec-policy"
  policy = <<EOF
{
  "Statement": [
    {
     	"Effect": "Allow",
     	"Action": [
          	"ssmmessages:CreateControlChannel",
          	"ssmmessages:CreateDataChannel",
          	"ssmmessages:OpenControlChannel",
          	"ssmmessages:OpenDataChannel"
     	],
    	"Resource": "*"
    }
  ],
  "Version": "2012-10-17"
}
EOF
}

resource "aws_iam_role_policy_attachment" "ecs_exec_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.ecs_exec_policy.arn
}

resource "aws_iam_policy" "sqs_policy" {
  name   = "sqs-policy"
  policy = <<EOF
{
  "Statement": [
    {
     	"Effect": "Allow",
     	"Action": [
          	"sqs:DeleteMessage",
            "sqs:ReceiveMessage",
            "sqs:SendMessage"
     	],
        "Resource": "arn:aws:sqs:${var.region}:${var.account_id}:*"
    }
  ],
  "Version": "2012-10-17"
}
EOF
}

resource "aws_iam_role_policy_attachment" "sqs_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.sqs_policy.arn
}