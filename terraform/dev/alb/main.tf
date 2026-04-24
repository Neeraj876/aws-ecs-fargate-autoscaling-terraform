terraform {
  backend "s3" {
    bucket         = "terraform-state-fargate-089600761813-us-east-1"
    dynamodb_table = "terraform-lock-fargate-us-east-1"
    encrypt        = true
    key            = "dev-alb.tfstate"
    region         = "us-east-1"
  }
}

provider "aws" {
  allowed_account_ids = [var.account_id]
  region              = var.region
}

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "terraform-state-fargate-089600761813-us-east-1"
    key    = "dev-network.tfstate"
    region = var.region
  }
}

module "alb" {
  source = "../../modules/alb"

  account_id = var.account_id
  env        = var.env
  project    = var.project
  region     = var.region

  vpc        = data.terraform_remote_state.network.outputs.vpc
  lb_subnets = data.terraform_remote_state.network.outputs.subnets_public

  lb_sg         = data.terraform_remote_state.network.outputs.sg_alb
  lb_ssl_policy = "ELBSecurityPolicy-2016-08"
  main_domain   = "app.krevox.in"

  logs_enabled    = true
  logs_prefix     = "dev-flask"
  logs_bucket     = "krevox-app-dev-lb-logs"
  logs_expiration = 90


  create_aliases = [
    {
      name = "flask"
      zone = "app.krevox.in"
    }
  ]

  alarm_sns_topic_name = "udemy-dev-alerts"
}
