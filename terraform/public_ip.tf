
resource "azurerm_public_ip" "ecosort_public_ip" {
  name                = "ecosort-public-ip"
  location            = var.location
  resource_group_name = var.resource_group_name

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    Project     = "EcoSort"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
