output "vm_name" {
  description = "EcoSort Azure Virtual Machine name"
  value       = azurerm_linux_virtual_machine.ecosort_vm.name
}

output "vm_public_ip" {
  description = "EcoSort VM public IP address"
  value       = azurerm_public_ip.ecosort_public_ip.ip_address
}

output "resource_group_name" {
  description = "EcoSort Azure Resource Group"
  value       = var.resource_group_name
}
