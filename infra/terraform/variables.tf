variable "aws_region" {
  description = "AWS region for the demonstration server."
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type. Confirm current Free Tier eligibility before applying."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Your public IPv4 address in CIDR notation, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr))
    error_message = "ssh_cidr must be a valid IPv4 CIDR range, such as 203.0.113.10/32."
  }
}

variable "public_key_path" {
  description = "Path to the SSH public key that matches your local private key."
  type        = string
}

variable "key_pair_name" {
  description = "Name for the EC2 key pair registration."
  type        = string
  default     = "snipops-demo"
}

variable "root_volume_size_gib" {
  description = "Root disk size in GiB. Keep this within the account's free allowance."
  type        = number
  default     = 8

  validation {
    condition     = var.root_volume_size_gib >= 8
    error_message = "root_volume_size_gib must be at least 8 GiB for the selected Ubuntu AMI."
  }
}
