terraform {
  backend "azurerm" {
    resource_group_name  = var.tfstate_rg_name
    storage_account_name = var.tfstate_sa_name
    container_name       = var.tfstate_container_name
    use_oidc             = true
  }
}

variable "tfstate_rg_name"        { type = string }
variable "tfstate_sa_name"        { type = string }
variable "tfstate_container_name" { type = string }
