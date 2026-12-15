variable "vpc_name" {
  description = "Name tag of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block of the public (web) subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block of the private (database) subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for both subnets"
  type        = string
}
