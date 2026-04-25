locals {
  resource_name_suffix = "${lower(var.project_name)}-${lower(var.env)}"
}

resource "azurerm_databricks_workspace" "dbx" {
  name                        = "dbx-${local.resource_name_suffix}"
  resource_group_name         = var.resource_group_name
  managed_resource_group_name = "${var.resource_group_name}-uc-dbx-managed"
  location                    = var.location
  sku                         = "premium"
  #public_network_access_enabled = false
  #network_security_group_rules_required = "NoAzureDatabricksRules" # TODO

  custom_parameters {
    virtual_network_id                                   = var.virtual_network_id
    public_subnet_name                                   = var.public_subnet_name
    private_subnet_name                                  = var.private_subnet_name
    public_subnet_network_security_group_association_id  = var.public_subnet_network_security_group_association_id
    private_subnet_network_security_group_association_id = var.private_subnet_network_security_group_association_id
    no_public_ip                                         = true
  }
  #   # We need this, otherwise destroy doesn't cleanup things correctly
  #   depends_on = [
  #     azurerm_subnet_network_security_group_association.pubsub_sg_dbx_association,
  #     azurerm_subnet_network_security_group_association.privsub_sg_dbx_association
  #   ]
  # depends_on = var.depends_on
}

