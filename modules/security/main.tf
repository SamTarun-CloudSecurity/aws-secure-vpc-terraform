# ---------------------------------------------------------------------------
# Security module: Web and DB security groups (stateful, instance-level).
# Rules are separate resources (aws_vpc_security_group_*_rule), the current
# AWS-provider best practice: each rule can be added/removed independently.
# NOTE: SG name and description cannot be changed in place; changing them
# would force Terraform to DESTROY and recreate the group.
# ---------------------------------------------------------------------------

resource "aws_security_group" "web" {
  name        = "Project01-Web-SG"
  description = "Security Group for web server"
  vpc_id      = var.vpc_id
}

# HTTP only from one trusted IP (testing stage).
resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.http_allowed_cidr
}

# HTTPS open to the world (normal for a public website).
resource "aws_vpc_security_group_ingress_rule" "web_https" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# SSH source comes from a variable so it can be locked down to a trusted IP.
resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.ssh_allowed_cidr
}

resource "aws_vpc_security_group_egress_rule" "web_all_out" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "-1" # all protocols
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_security_group" "db" {
  name        = "Project01-DB-SG"
  description = "Allow MySQL only from Web SG"
  vpc_id      = var.vpc_id
}

# MySQL allowed ONLY from instances that carry the Web SG (SG referencing),
# not from an IP range. If the web server's IP changes, this still works.
resource "aws_vpc_security_group_ingress_rule" "db_mysql_from_web" {
  security_group_id            = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  referenced_security_group_id = aws_security_group.web.id
}

resource "aws_vpc_security_group_egress_rule" "db_all_out" {
  security_group_id = aws_security_group.db.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
