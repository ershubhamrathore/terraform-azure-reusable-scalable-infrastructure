resource "azurerm_network_interface" "nic1" {
  for_each = var.nics

  name                      = each.value.nic-name
  location                  = each.value.nic-location
  resource_group_name       = each.value.rg-name
  
  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = data.azurerm_public_ip.pip[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_nic" {
  for_each = var.nics

  network_interface_id      = azurerm_network_interface.nic1[each.key].id
  network_security_group_id = data.azurerm_network_security_group.nsg[each.key].id
}