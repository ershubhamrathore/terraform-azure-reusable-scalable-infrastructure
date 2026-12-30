#Add the required entry in terraform.tfvars. The hardcoded values provided above are for reference only; update them according to your respective LLD (Low-Level Design).

rgs = {
  dev = {
    rg-name     = "rg-nextops"
    rg-location = "centralindia"
  }
}

vnets = {
  dev = {
    vnet-name     = "vnet-nextops"
    vnet-location = "centralindia"
    rg-name       = "rg-nextops"
    address_space = ["10.0.0.0/16"]
  }
}

subnets = {
  dev = {
    subnet-name      = "subnet-nextops-dev"
    rg-name          = "rg-nextops"
    vnet-name        = "vnet-nextops"
    address_prefixes = ["10.0.1.0/24"]
  }
}

pips = {
  dev = {
    pip-name     = "pip-nextops-dev"
    pip-location = "centralindia"
    rg-name      = "rg-nextops"
  }
}


nsgs = {
  dev = {
    nsg-name     = "nsg-nextops-dev"
    nsg-location = "centralindia"
    rg-name      = "rg-nextops"

    http-name     = "Allow-HTTP-80"
    http-priority = 100
    http-port     = "80"
    http-source   = "*"

    ssh-name     = "Allow-SSH-22"
    ssh-priority = 110
    ssh-port     = "22"
    # Replace - YOUR_PUBLIC_IP.
    ssh-source = "*"
  }
}

nics = {
  dev = {
    nic-name     = "nic-nextops-dev"
    nic-location = "centralindia"
    rg-name      = "rg-nextops"
    subnet-name  = "subnet-nextops-dev"
    vnet-name    = "vnet-nextops"
    pip-name     = "pip-nextops-dev"
    nsg-name     = "nsg-nextops-dev"
  }
}

vms = {
  dev = {
    vm-name        = "vm-nextops-dev"
    vm-location    = "centralindia"
    rg-name        = "rg-nextops"
    admin-username = "azureadmin"
    # Replace locally with a strong password before applying. Do not commit it.
    admin-password = "Devops@12345"
    nic-name       = "nic-nextops-dev"
  }
}
