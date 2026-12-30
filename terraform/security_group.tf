
resource "azurerm_network_security_group" "ecosort_nsg" {
  name                = "ecosort-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    Project     = "EcoSort"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "Allow-SSH-Approved-IP"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "103.178.166.96/32"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.ecosort_nsg.name
}

resource "azurerm_network_security_rule" "allow_http" {
  name                        = "Allow-HTTP"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.ecosort_nsg.name
}
