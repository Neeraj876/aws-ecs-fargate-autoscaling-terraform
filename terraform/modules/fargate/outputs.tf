output "ecs_cluster_name" {
  value = aws_ecs_cluster.ecs-app-cluster.name
}

output "ecs_service_name" {
  value = aws_ecs_service.ecs-app-service.name
}

output "app_name" {
  value = var.app_name
}
