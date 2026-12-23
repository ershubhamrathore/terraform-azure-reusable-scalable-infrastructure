resource "azurerm_network_security_group" "nsg1" {
  for_each = var.nsgs

  name                = each.value.nsg-name
  location            = each.value.nsg-location
  resource_group_name = each.value.rg-name

  security_rule {
    name                       = each.value.security-name
    priority                   = each.value.security-priority
    direction                  = each.value.security-direction
    access                     = each.value.security-access
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

}
