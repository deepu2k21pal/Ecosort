
resource "azurerm_virtual_network" "ecosort_vnet" {
  name                = "ecosort-vnet"
  address_space       = ["10.20.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = {
    Project     = "EcoSort"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_subnet" "ecosort_subnet" {
  name                 = "ecosort-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.ecosort_vnet.name
  address_prefixes     = ["10.20.1.0/24"]
}
