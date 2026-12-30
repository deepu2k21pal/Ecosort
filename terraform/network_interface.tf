
resource "azurerm_network_interface" "ecosort_nic" {
  name                = "ecosort-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.ecosort_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.ecosort_public_ip.id
  }

  tags = {
    Project     = "EcoSort"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_network_interface_security_group_association" "ecosort_nic_nsg" {
  network_interface_id      = azurerm_network_interface.ecosort_nic.id
  network_security_group_id = azurerm_network_security_group.ecosort_nsg.id
}
