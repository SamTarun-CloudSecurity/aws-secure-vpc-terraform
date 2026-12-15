# Root module: wires the network and security modules together.

module "network" {
  source = "./modules/network"

  vpc_name            = var.vpc_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}

module "security" {
  source = "./modules/security"

  vpc_id            = module.network.vpc_id # output of one module feeds another
  http_allowed_cidr = var.http_allowed_cidr
  ssh_allowed_cidr  = var.ssh_allowed_cidr
}
