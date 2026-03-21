module "networking" {
  source = "../../../modules/azure/networking"

  location          = var.location
  project_name      = var.project_name
  env               = var.env
  cidr              = var.cidr
}

module "databricks" {
  source = "../../../modules/azure/databricks"

  location                                             = var.location
  project_name                                         = var.project_name
  env                                                  = var.env
  resource_group_name                                  = module.networking.resource_group_name
  virtual_network_id                                   = module.networking.virtual_network_id
  public_subnet_name                                   = module.networking.public_subnet_name
  private_subnet_name                                  = module.networking.private_subnet_name
  public_subnet_network_security_group_association_id  = module.networking.public_subnet_network_security_group_association_id
  private_subnet_network_security_group_association_id = module.networking.private_subnet_network_security_group_association_id

#   depends_on = [module.networking]
}


module "storage" {
  source = "../../../modules/azure/storage"

  location          = var.location
  project_name      = var.project_name
  env               = var.env
  resource_group_name = module.networking.resource_group_name
}

