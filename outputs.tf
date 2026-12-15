output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_id" {
  value = module.network.public_subnet_id
}

output "private_subnet_id" {
  value = module.network.private_subnet_id
}

output "web_sg_id" {
  value = module.security.web_sg_id
}

output "db_sg_id" {
  value = module.security.db_sg_id
}
