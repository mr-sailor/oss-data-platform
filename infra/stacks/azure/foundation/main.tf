# - RG
# - networking
# - key vault
# - storage account (ADLS)
# - containers
# - IAM

module "networking" {
  source = "../../../modules/azure/networking"

  location     = var.location
  project_name = var.project_name
  env          = var.env
  cidr         = var.cidr
}

module "storage" {
  source = "../../../modules/azure/storage"

  location            = var.location
  project_name        = var.project_name
  env                 = var.env
  resource_group_name = module.networking.resource_group_name
}

