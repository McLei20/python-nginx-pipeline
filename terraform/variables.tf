variable "aws_region" {
  type        = string
  description = "AWS server region"
  default     = "ap-southeast-1"
}

variable "instance_type" {
  type        = string
  description = "Type of EC2 instance type"
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "Allow SSHing to the provided IP"
}
variable "public_key_path" {
  type        = string
  description = "Path for generated ssh key"
  default     = "~/.ssh/id_ed25519.pub"
}
