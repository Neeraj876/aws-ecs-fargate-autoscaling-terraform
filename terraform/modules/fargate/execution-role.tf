resource "aws_iam_role" "ec2_ecs_execution_role" {
  name               = "fargate-ecs-execution-role"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.ec2_ecs_execution_policy.json
}

data "aws_iam_policy_document" "ec2_ecs_execution_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ecs_execution_role_attachment" {
  role       = aws_iam_role.ec2_ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_policy" "ssm_params_policy" {
  name   = "ssm-params-policy"
  policy = <<EOF
{
  "Statement": [
    {
     	"Effect": "Allow",
     	"Action": [
          	 "ssm:GetParameters"
     	],
    	"Resource": [
            "arn:aws:ssm:${var.region}:${var.account_id}:parameter/${var.project}/${var.env}/${var.app_name}/*"
        ]
    }
  ],
  "Version": "2012-10-17"
}
EOF
}

resource "aws_iam_role_policy_attachment" "ssm_params_policy_attachment" {
  role       = aws_iam_role.ec2_ecs_execution_role.name
  policy_arn = aws_iam_policy.ssm_params_policy.arn
}