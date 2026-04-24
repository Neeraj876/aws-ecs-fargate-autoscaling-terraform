variable "app_name" {
  type = string
}

variable "app_image" {
  type = string
}

variable "app_port" {
  type = number
}

variable "app_count" {
  type = number
}

variable "fargate_cpu" {
  type = number
}

variable "fargate_memory" {
  type = number
}

variable "fargate_ecs_task_sg" {
  description = "The Fargate ECS task security group"
}

variable "fargate_subnets" {}

variable "tg_arn" {
  type = string
}

variable "listener_443_arn" {
  type        = string
  description = "Listener for the TG (443)"
}

variable "runtime_platform" {
  type        = string
  description = "The CPU architecture that ECS tasks run on"
}

variable "app_environments" {
  type        = list(map(string))
  description = "The prefix identifier used when defining resource names"
}

variable "app_secrets" {
  type        = list(map(string))
  description = "The prefix identifier used when defining resource names"
}
