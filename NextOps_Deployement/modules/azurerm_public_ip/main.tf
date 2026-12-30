resource "azurerm_public_ip" "pip1" {
  for_each = var.pips

  name                = each.value.pip-name
  location            = each.value.pip-location
  resource_group_name = each.value.rg-name
  allocation_method   = "Static"
}
