# ---------------------------------------------------------------------------
# Network module: VPC, subnets, Internet Gateway, route tables, private NACL.
# All of these were created in the AWS Console and IMPORTED into Terraform.
# ---------------------------------------------------------------------------

# The VPC is our private, isolated network inside AWS (10.0.0.0/16 = 65,536 IPs).
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true  # AWS DNS resolver works inside the VPC
  enable_dns_hostnames = false # instances do not get public DNS names

  tags = {
    Name = var.vpc_name
  }
}

# Public subnet: holds the web server. "Public" only because its route
# table sends 0.0.0.0/0 to the Internet Gateway.
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false # public IPs are assigned per-instance, not automatically

  tags = {
    Name = "Project01-Public-Subnet"
  }
}

# Private subnet: holds the database. No route to the internet at all.
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "Project01-Private-Subnet"
  }
}

# Internet Gateway: the VPC's door to the internet (free; no hourly cost).
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "project01-IGW"
  }
}

# Public route table: the local 10.0.0.0/16 route is automatic and is NOT
# written here. We only declare the default route to the Internet Gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "project01-Public-RT"
  }
}

# Private route table: local route only. No NAT Gateway (cost decision),
# so instances here cannot reach the internet.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "Project01-Private-RT"
  }
}

# Associations link each subnet to its route table.
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Private NACL: a stateless firewall at the SUBNET level (second layer after
# security groups). Because NACLs are stateless, return traffic must be
# allowed explicitly: MySQL replies go back to the web subnet on
# ephemeral ports 1024-65535. Everything else hits the implicit deny (32767).
resource "aws_network_acl" "private" {
  vpc_id     = aws_vpc.this.id
  subnet_ids = [aws_subnet.private.id]

  ingress {
    rule_no    = 100
    protocol   = "6" # TCP
    action     = "allow"
    cidr_block = var.public_subnet_cidr
    from_port  = 3306
    to_port    = 3306
  }

  egress {
    rule_no    = 100
    protocol   = "6" # TCP
    action     = "allow"
    cidr_block = var.public_subnet_cidr
    from_port  = 1024
    to_port    = 65535
  }

  tags = {
    Name = "Project01-Private-NACL"
  }
}
