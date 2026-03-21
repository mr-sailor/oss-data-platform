data "terraform_remote_state" "foundation" {
  backend = "local"

  config = {
    path = var.foundation_state_path
  }
}

module "databricks" {
  source = "../../../modules/azure/databricks"

  location                                             = var.location
  project_name                                         = var.project_name
  env                                                  = var.env
  resource_group_name                                  = data.terraform_remote_state.foundation.outputs.resource_group_name
  virtual_network_id                                   = data.terraform_remote_state.foundation.outputs.virtual_network_id
  public_subnet_name                                   = data.terraform_remote_state.foundation.outputs.public_subnet_name
  private_subnet_name                                  = data.terraform_remote_state.foundation.outputs.private_subnet_name
  public_subnet_network_security_group_association_id  = data.terraform_remote_state.foundation.outputs.public_subnet_network_security_group_association_id
  private_subnet_network_security_group_association_id = data.terraform_remote_state.foundation.outputs.private_subnet_network_security_group_association_id
}