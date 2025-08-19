output "console_url" {
  value = azurerm_redhat_openshift_cluster.aro.console_url
}

output "api_url" {
  value = azurerm_redhat_openshift_cluster.aro.api_server_url
}
