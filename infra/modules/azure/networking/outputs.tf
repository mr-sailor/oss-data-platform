output "name" {
  value = azurerm_resource_group.rg.name
}

output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "virtual_network_id" {
  value = azurerm_virtual_network.vnet.id
}

output "public_subnet_name" {
  value = azurerm_subnet.subnet_pub_dbx.name
}

output "private_subnet_name" {
  value = azurerm_subnet.subnet_priv_dbx.name
}

output "public_subnet_network_security_group_association_id" {
  value = azurerm_subnet_network_security_group_association.pubsub_sg_dbx_association.id
}

output "private_subnet_network_security_group_association_id" {
  value = azurerm_subnet_network_security_group_association.privsub_sg_dbx_association.id
}