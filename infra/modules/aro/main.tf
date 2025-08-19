resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

locals {
  use_existing_subnets = var.existing_master_subnet_id != null && var.existing_worker_subnet_id != null
}

resource "azurerm_virtual_network" "vnet" {
  count               = var.create_network && !local.use_existing_subnets ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "master" {
  count                = var.create_network && !local.use_existing_subnets ? 1 : 0
  name                 = "master"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet[0].name
  address_prefixes     = [var.master_subnet_cidr]
  delegation {
    name = "aromaster"
    service_delegation {
      name = "Microsoft.RedHatOpenShift/OpenShiftClusters"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action"
      ]
    }
  }
}

resource "azurerm_subnet" "worker" {
  count                = var.create_network && !local.use_existing_subnets ? 1 : 0
  name                 = "worker"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet[0].name
  address_prefixes     = [var.worker_subnet_cidr]
  delegation {
    name = "aroworker"
    service_delegation {
      name = "Microsoft.RedHatOpenShift/OpenShiftClusters"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action"
      ]
    }
  }
}

locals {
  master_subnet_id = local.use_existing_subnets ? var.existing_master_subnet_id : azurerm_subnet.master[0].id
  worker_subnet_id = local.use_existing_subnets ? var.existing_worker_subnet_id : azurerm_subnet.worker[0].id
}

resource "azurerm_redhat_openshift_cluster" "aro" {
  name                = var.cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
  cluster_profile {
    domain      = var.domain_prefix
    version     = var.openshift_version
    pull_secret = var.pull_secret
  }
  service_principal {
    client_id     = var.sp_client_id
    client_secret = var.sp_client_secret
  }
  network_profile {
    pod_cidr     = "10.128.0.0/14"
    service_cidr = "172.30.0.0/16"
  }
  master_profile {
    vm_size   = var.master_vm_size
    subnet_id = local.master_subnet_id
  }
  worker_profile {
    vm_size   = var.worker_vm_size
    subnet_id = local.worker_subnet_id
    count     = var.worker_count
  }
  apiserver_profile {
    visibility = var.api_server_visibility
  }
  ingress_profile {
    name       = "default"
    visibility = var.ingress_visibility
  }
}
