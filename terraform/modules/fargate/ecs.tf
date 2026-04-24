resource "aws_ecs_cluster" "ecs-app-cluster" {
  name = "${var.env}-${var.app_name}-ecs-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_cluster_capacity_providers" "example" {
  cluster_name = aws_ecs_cluster.ecs-app-cluster.name

#   capacity_providers = ["FARGATE", "FARGATE_SPOT"]
  capacity_providers = ["FARGATE_SPOT"]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 1
    capacity_provider = "FARGATE_SPOT"
  }
}

data "template_file" "app" {
  # maybe template should be a variable
  template = file("${path.module}/templates/app.json")

  vars = {
    app_name         = var.app_name
    app_image        = var.app_image
    app_port         = var.app_port
    app_env          = var.env
    project          = var.project
    region           = var.region
    account_id       = var.account_id
    fargate_cpu      = var.fargate_cpu
    fargate_memory   = var.fargate_memory
    app_environments = jsonencode(var.app_environments)
    app_secrets      = jsonencode(var.app_secrets)
  }
}

resource "aws_ecs_task_definition" "app" {
  family                = var.app_name
  container_definitions = data.template_file.app.rendered

  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.fargate_cpu
  memory                   = var.fargate_memory

  runtime_platform {
    operating_system_family = "LINUX"
    # Available X86_64, ARM64; ARM64 - much more cheaper option, especially if take saving compute plan
    cpu_architecture = var.runtime_platform
  }

  # role that the Amazon ECS service and the Docker daemon can assume
  execution_role_arn = aws_iam_role.ec2_ecs_execution_role.arn

  # role that allows your Amazon ECS container task to make calls to other AWS services
  task_role_arn = aws_iam_role.ecs_task_role.arn
}

resource "aws_ecs_service" "ecs-app-service" {
  name                   = "${var.env}-${var.app_name}-fargate-service"
  cluster                = aws_ecs_cluster.ecs-app-cluster.id
  task_definition        = aws_ecs_task_definition.app.arn
  desired_count          = var.app_count

  # capacity_provider_strategy {
  #   capacity_provider = "FARGATE_SPOT"
  #   weight = 1
  # }

  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight = 2
  }

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight = 1
    base   = 1
  }

  enable_execute_command = true

  network_configuration {
    security_groups  = [var.fargate_ecs_task_sg.id]
    subnets          = var.fargate_subnets[*].id
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = var.tg_arn
    container_name   = var.app_name
    container_port   = var.app_port
  }

  depends_on = [var.listener_443_arn]
}
