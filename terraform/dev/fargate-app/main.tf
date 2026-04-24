terraform {
  backend "s3" {
    bucket         = "terraform-state-fargate-089600761813-us-east-1"
    dynamodb_table = "terraform-lock-fargate-us-east-1"
    encrypt        = true
    key            = "stage-fargate-app.tfstate"
    region         = "us-east-1"
  }
}

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "terraform-state-fargate-089600761813-us-east-1"
    key    = "dev-network.tfstate"
    region = var.region
  }
}

data "terraform_remote_state" "alb" {
  backend = "s3"

  config = {
    bucket = "terraform-state-fargate-089600761813-us-east-1"
    key    = "dev-alb.tfstate"
    region = var.region
  }
}

provider "aws" {
  allowed_account_ids = [var.account_id]
  region              = var.region
}

locals {
  app_name                 = "app"
  ssm_secret_path_prefix   = "arn:aws:ssm:${var.region}:${var.account_id}:parameter/${var.project}/${var.env}/${local.app_name}"
}

module "fargate" {
  source = "../../modules/fargate"

  account_id = var.account_id
  env        = var.env
  project    = var.project
  region     = var.region

  fargate_cpu       = 256
  fargate_memory    = 512
  # Available X86_64, ARM64; ARM64 - much more cheaper option, especially if take saving compute plan
  # image build for specific platrofm must be used
  runtime_platform = "X86_64"
  #runtime_platform  = "ARM64"

  app_name          = local.app_name
  app_image         = "004571937517.dkr.ecr.eu-central-1.amazonaws.com/udemy-dev-app:latest"
  app_port          = 5000
  app_count         = 1
  app_environments  = [
    {"name": "MODE_TYPE", "value": "app"},
    {"name": "AWS_DEFAULT_REGION","value": var.region},
  ]
  app_secrets = [
    {"name": "AWS_ACCESS_KEY_ID", "valueFrom": "${local.ssm_secret_path_prefix}/AWS_ACCESS_KEY_ID"},
    {"name": "AWS_SECRET_ACCESS_KEY", "valueFrom": "${local.ssm_secret_path_prefix}/AWS_SECRET_ACCESS_KEY"},
  ]

  fargate_subnets     = data.terraform_remote_state.network.outputs.subnets_public
  fargate_ecs_task_sg = data.terraform_remote_state.network.outputs.sg_ecs_fargate_task

  tg_arn           = module.target_group.tg_arn
  listener_443_arn = data.terraform_remote_state.alb.outputs["listener_443_arn"]
}
