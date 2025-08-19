variable "cluster_name"        { type = string }
variable "location"            { type = string }
variable "resource_group_name" { type = string }
variable "tags"                { type = map(string) default = {} }
variable "create_network"       { type = bool default = true }
variable "vnet_name"            { type = string default = "aro-vnet" }
variable "vnet_cidr"            { type = string default = "10.0.0.0/22" }
variable "master_subnet_cidr"   { type = string default = "10.0.0.0/23" }
variable "worker_subnet_cidr"   { type = string default = "10.0.2.0/23" }
variable "existing_master_subnet_id" { type = string default = null }
variable "existing_worker_subnet_id" { type = string default = null }
variable "domain_prefix"         { type = string }
variable "openshift_version"     { type = string }
variable "api_server_visibility" { type = string default = "Public" }
variable "ingress_visibility"    { type = string default = "Public" }
variable "master_vm_size"  { type = string default = "Standard_D8s_v5" }
variable "worker_vm_size"  { type = string default = "Standard_D8s_v5" }
variable "worker_count"    { type = number default = 3 }
variable "sp_client_id"     { type = string }
variable "sp_client_secret" { type = string sensitive = true }
variable "pull_secret"      { type = string sensitive = true default = null }
