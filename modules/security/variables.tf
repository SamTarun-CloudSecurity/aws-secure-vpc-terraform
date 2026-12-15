variable "vpc_id" {
  description = "VPC the security groups belong to"
  type        = string
}

variable "http_allowed_cidr" {
  description = "CIDR allowed to reach the web server on port 80"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH (port 22) into the web server. Should be a single trusted IP (/32)."
  type        = string
}
