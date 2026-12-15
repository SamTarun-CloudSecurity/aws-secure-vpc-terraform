variable "vpc_name" {
  description = "Name tag of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR of the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR of the private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "AZ for both subnets"
  type        = string
  default     = "ap-south-1a"
}

variable "http_allowed_cidr" {
  description = "Trusted CIDR allowed on HTTP port 80"
  type        = string
}

# No default on purpose: you must consciously choose who can SSH in.
variable "ssh_allowed_cidr" {
  description = "Trusted CIDR allowed on SSH port 22 (use a /32)"
  type        = string
}
