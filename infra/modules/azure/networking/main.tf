locals {
  resource_name_suffix =  "${lower(var.project_name)}-${lower(var.env)}"
}

resource "azurerm_resource_group" "rg" {
  location = var.location
  name     = "rg-${local.resource_name_suffix}"
}

resource "azurerm_virtual_network" "vnet" {
  name                 = "vnet-${local.resource_name_suffix}"
  location             = azurerm_resource_group.rg.location
  resource_group_name  = azurerm_resource_group.rg.name
  address_space        = [var.cidr]
}

resource "azurerm_network_security_group" "nsg_dbx" {
  location            = azurerm_resource_group.rg.location
  name                = "nsg-dbx-${local.resource_name_suffix}"
  resource_group_name = azurerm_resource_group.rg.name
}


resource "azurerm_subnet" "subnet_pub_dbx" {
  name                  = "sub-pub-${local.resource_name_suffix}"
  resource_group_name   = azurerm_resource_group.rg.name
  virtual_network_name  = azurerm_virtual_network.vnet.name
  address_prefixes      = [cidrsubnet(var.cidr, 3, 0)]
  # https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet

  delegation {
    name = "databricks"
    service_delegation {
      name = "Microsoft.Databricks/workspaces"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"]
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "pubsub_sg_dbx_association" {
  network_security_group_id = azurerm_network_security_group.nsg_dbx.id
  subnet_id                 = azurerm_subnet.subnet_pub_dbx.id
}

resource "azurerm_subnet" "subnet_priv_dbx" {
  name                 = "sub-priv-${local.resource_name_suffix}"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [cidrsubnet(var.cidr, 3, 1)]

  # https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet

  delegation {
    name = "databricks"
    service_delegation {
      name = "Microsoft.Databricks/workspaces"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"]
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "privsub_sg_dbx_association" {
  network_security_group_id = azurerm_network_security_group.nsg_dbx.id
  subnet_id                 = azurerm_subnet.subnet_priv_dbx.id
}