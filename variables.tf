variable "region" {
  description = "AWS region to use"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "The ID of the deployed VPC"
  type        = string
}

variable "public_instance_id" {
  description = "Instance ID of the public EC2 instance"
  type        = string
}

variable "private_instance_id" {
  description = "Instance ID of the private EC2 instance"
  type        = string
}

variable "allowed_ip_range" {
  description = "List of IP address ranges allowed to access public services"
  type        = list(string)
}
