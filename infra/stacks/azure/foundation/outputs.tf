output "resource_group_name" {
  value = module.networking.resource_group_name
}

output "virtual_network_id" {
  value = module.networking.virtual_network_id
}

output "public_subnet_name" {
  value = module.networking.public_subnet_name
}

output "private_subnet_name" {
  value = module.networking.private_subnet_name
}

output "public_subnet_network_security_group_association_id" {
  value = module.networking.public_subnet_network_security_group_association_id
}

output "private_subnet_network_security_group_association_id" {
  value = module.networking.private_subnet_network_security_group_association_id
}