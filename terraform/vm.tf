resource "azurerm_linux_virtual_machine" "ecosort_vm" {
  name                = "ecosort-vm"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = "Standard_B2ls_v2"
  zone                = "3"

  admin_username                  = "azureuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.ecosort_nic.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("/root/.ssh/ecosort-azure-key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Project     = "EcoSort"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
