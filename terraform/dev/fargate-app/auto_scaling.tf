# module "auto_scaling_fargate_predefined_cpu_ram" {
#   source = "../../modules/autoscaling-fargate-predefined-cpu-ram"
#
#   account_id = var.account_id
#   env        = var.env
#   project    = var.project
#   region     = var.region
#
#   auto_scale_min_capacity = 1
#   auto_scale_max_capacity = 3
#
#   desired_memory_utilization = 80
#   desired_cpu_utilization    = 80
#
#   ecs_cluster_name = module.fargate.ecs_cluster_name
#   ecs_service_name = module.fargate.ecs_service_name
#   app_name         = module.fargate.app_name
# }

# module "auto_scaling_fargate_step" {
#  source = "../../modules/autoscaling-fargate-step-utilization"

#  account_id = var.account_id
#  env        = var.env
#  project    = var.project
#  region     = var.region

#  auto_scale_min_capacity = 1
#  auto_scale_max_capacity = 3

#  alarm_high_threshold = 70
#  alarm_low_threshold  = 20
#  autoscaling_metric   = "CPUUtilization"

#  ecs_cluster_name = module.fargate.ecs_cluster_name
#  ecs_service_name = module.fargate.ecs_service_name
#  app_name         = module.fargate.app_name
# }


# module "auto_scaling_fargate_predefined_sqs" {
#   source = "../../modules/autoscaling-fargate-predefined-sqs"
#
#   account_id = var.account_id
#   env        = var.env
#   project    = var.project
#   region     = var.region
#
#   auto_scale_min_capacity = 1
#   auto_scale_max_capacity = 3
#   sqs_target_value        = 10
#   sqs_queue_name          = "dev_sample_queue"
#
#   ecs_cluster_name = module.fargate.ecs_cluster_name
#   ecs_service_name = module.fargate.ecs_service_name
#   app_name         = module.fargate.app_name
#
#   depends_on = [module.auto_scaling_fargate_predefined_cpu_ram]
# }