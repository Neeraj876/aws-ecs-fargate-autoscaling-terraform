variable "ecs_cluster_name" {
  type = string
}

variable "ecs_service_name" {
  type = string
}

variable "app_name" {
  type = string
}

variable "auto_scale_min_capacity" {
  type = number
}

variable "auto_scale_max_capacity" {
  type = number
}

variable "alarm_high_threshold" {
  type = number
}

variable "alarm_low_threshold" {
  type = number
}

variable "autoscaling_metric" {
  type = string

  validation {
    condition     = contains(["CPUUtilization", "MemoryUtilization"], var.autoscaling_metric)
    error_message = "Valid values for var: autoscaling_metric are: CPUUtilization, MemoryUtilization."
  }
}