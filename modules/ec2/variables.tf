variable "instance_count" {
  description = "Number of instances to launch"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "Type of instance to launch"
  type        = string
  default     = "t2.micro"
}

variable "ami_id" {
  description = "AMI ID to launch"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "ec2_sg_id" {
  description = "Security Group ID for EC2"
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the Target Group"
  type        = string
}
