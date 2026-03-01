variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-west-3" # Paris — closest to Tunisia
}

variable "project_name" {
  description = "Name used to tag and name all resources"
  type        = string
  default     = "tunijob"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro" # Free tier eligible
}

variable "ssh_public_key_path" {
  description = "Path to the local SSH public key to register as an EC2 key pair"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH into the instance (restrict to your IP)"
  type        = string
  default     = "0.0.0.0/0" # ⚠️ Change this to your IP for production!
}
