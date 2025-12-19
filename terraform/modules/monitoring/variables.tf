variable "environment" {
  description = "Environment name"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "alb_arn" {
  description = "ALB ARN for monitoring"
  type        = string
}

variable "target_group_arn" {
  description = "Target Group ARN suffix for monitoring"
  type        = string
}

variable "asg_name" {
  description = "Auto Scaling Group name"
  type        = string
}

variable "alarm_email" {
  description = "Email address for alarm notifications"
  type        = string
}

variable "cpu_threshold" {
  description = "CPU utilization threshold for alarms"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Memory utilization threshold for alarms"
  type        = number
  default     = 85
}

variable "disk_threshold" {
  description = "Disk utilization threshold for alarms"
  type        = number
  default     = 90
}

variable "error_rate_threshold" {
  description = "Error rate threshold (5xx responses per minute)"
  type        = number
  default     = 10
}

variable "response_time_threshold" {
  description = "Response time threshold in seconds"
  type        = number
  default     = 2
}
