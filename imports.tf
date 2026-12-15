# Import blocks (Terraform >= 1.5): declare "this existing AWS object belongs
# to this Terraform address". They run during plan/apply, show up in the plan
# for review, and only write to Terraform STATE - they never change AWS.

# ---- Network ----
import {
  to = module.network.aws_vpc.this
  id = "vpc-023102369d01ebf3e"
}

import {
  to = module.network.aws_subnet.public
  id = "subnet-0d27c154d85ff6031"
}

import {
  to = module.network.aws_subnet.private
  id = "subnet-07914492e92274acf"
}

import {
  to = module.network.aws_internet_gateway.this
  id = "igw-033f21b819d08f013"
}

import {
  to = module.network.aws_route_table.public
  id = "rtb-068a57f9c0cfc3c69"
}

import {
  to = module.network.aws_route_table.private
  id = "rtb-0b21e500a6bec72b8"
}

# Association import ID format: <subnet-id>/<route-table-id>
import {
  to = module.network.aws_route_table_association.public
  id = "subnet-0d27c154d85ff6031/rtb-068a57f9c0cfc3c69"
}

import {
  to = module.network.aws_route_table_association.private
  id = "subnet-07914492e92274acf/rtb-0b21e500a6bec72b8"
}

import {
  to = module.network.aws_network_acl.private
  id = "acl-05ad4c4edcf20c462"
}

# ---- Security groups ----
import {
  to = module.security.aws_security_group.web
  id = "sg-09f7b7ee288a914ba"
}

import {
  to = module.security.aws_security_group.db
  id = "sg-03101aa4b154fe58d"
}

# ---- Security group rules (IDs from describe-security-group-rules) ----
import {
  to = module.security.aws_vpc_security_group_ingress_rule.web_http
  id = "sgr-07091d81a0f895fc4"
}

import {
  to = module.security.aws_vpc_security_group_ingress_rule.web_https
  id = "sgr-00c55b6f85e836aba"
}

import {
  to = module.security.aws_vpc_security_group_ingress_rule.web_ssh
  id = "sgr-091987dac9b35f8bd"
}

import {
  to = module.security.aws_vpc_security_group_egress_rule.web_all_out
  id = "sgr-0561de5f0266ee5a3"
}

import {
  to = module.security.aws_vpc_security_group_ingress_rule.db_mysql_from_web
  id = "sgr-0d9d20b4da5b420ea"
}

import {
  to = module.security.aws_vpc_security_group_egress_rule.db_all_out
  id = "sgr-0ca595909b3eab73a"
}
