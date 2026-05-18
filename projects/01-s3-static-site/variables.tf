variable "project_name" {
  description = "Short identifier for the project — used as a prefix for resource names"
  type        = string
  default     = "alastair-portfolio"
}

variable "aws_region" {
  description = "AWS Region where resources will be deployed"
  type        = string
  default     = "eu-west-2"
}

variable "environment" {
  description = "Deployment environment tag (dev, staging, prod)"
  type        = string
  default     = "dev"
}