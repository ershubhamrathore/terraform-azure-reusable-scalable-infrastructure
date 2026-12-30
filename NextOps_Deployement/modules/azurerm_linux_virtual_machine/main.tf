resource "azurerm_linux_virtual_machine" "vm1" {
  for_each = var.vms

  name                            = each.value.vm-name
  location                        = each.value.vm-location
  resource_group_name             = each.value.rg-name
  admin_username                  = each.value.admin-username
  admin_password                  = each.value.admin-password
  disable_password_authentication = false
  size                            = "Standard_D2s_v5"

  network_interface_ids = [
    data.azurerm_network_interface.nic[each.key].id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  # Custom Data - NGINX Installation
  custom_data = base64encode(<<-EOF
    #!/bin/bash

    apt-get update -y
    apt-get install -y nginx

    systemctl enable nginx
    systemctl start nginx

    echo "<h1>NGINX Installed Successfully!</h1>" > /var/www/html/index.html
  EOF
  )

}