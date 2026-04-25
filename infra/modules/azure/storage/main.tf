locals {
  resource_name_suffix = "${lower(var.project_name)}${lower(var.env)}"
}

resource "azurerm_storage_account" "sa" {
  name                     = "sa${local.resource_name_suffix}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "LRS"
  # ADLS Gen2: hierarchical namespace (required for abfss:// Data Lake semantics).
  is_hns_enabled = true
  # lifecycle {
  #   prevent_destroy = true
  # }

  #   tags = var.tags
}

resource "azurerm_storage_container" "sa_container" {
  name                  = "sa-container-${local.resource_name_suffix}"
  storage_account_id    = azurerm_storage_account.sa.id
  container_access_type = "private"
  # lifecycle {
  #   prevent_destroy = true
  # }
}