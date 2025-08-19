module "aro" {
  source = "./modules/aro"
  cluster_name         = var.cluster_name
  location             = var.location
  resource_group_name  = var.resource_group_name
  tags                 = var.tags
  create_network       = var.create_network
  vnet_name            = var.vnet_name
  vnet_cidr            = var.vnet_cidr
  master_subnet_cidr   = var.master_subnet_cidr
  worker_subnet_cidr   = var.worker_subnet_cidr
  existing_master_subnet_id = var.existing_master_subnet_id
  existing_worker_subnet_id = var.existing_worker_subnet_id
  domain_prefix        = var.domain_prefix
  openshift_version    = var.openshift_version
  api_server_visibility = var.api_server_visibility
  ingress_visibility    = var.ingress_visibility
  master_vm_size       = var.master_vm_size
  worker_vm_size       = var.worker_vm_size
  worker_count         = var.worker_count
  sp_client_id         = var.sp_client_id
  sp_client_secret     = var.sp_client_secret
  pull_secret          = var.pull_secret
}

output "console_url" {
  value = module.aro.console_url
}

output "api_url" {
  value = module.aro.api_url
}
