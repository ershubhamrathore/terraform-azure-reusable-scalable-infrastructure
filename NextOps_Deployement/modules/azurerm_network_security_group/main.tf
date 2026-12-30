resource "azurerm_network_security_group" "nsg1" {
  for_each = var.nsgs

  name                = each.value.nsg-name
  location            = each.value.nsg-location
  resource_group_name = each.value.rg-name

  security_rule {
    name                       = each.value.http-name
    priority                   = each.value.http-priority
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = each.value.http-port
    source_address_prefix      = each.value.http-source
    destination_address_prefix = "*"
  }

    security_rule {
    name                       = each.value.ssh-name
    priority                   = each.value.ssh-priority
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = each.value.ssh-port
    source_address_prefix      = each.value.ssh-source
    destination_address_prefix = "*"
  }


}