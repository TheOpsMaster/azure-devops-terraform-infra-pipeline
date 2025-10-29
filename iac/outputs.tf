# iac/outputs.tf

output "nginx_proxy_url" {
  description = "The full public URL of the Nginx Reverse Proxy Container App."
  value       = azurerm_container_app.nginx_proxy.ingress[0].fqdn
}

output "resource_group_name" {
  description = "The name of the resource group."
  value       = azurerm_resource_group.rg.name
}

output "acr_login_server" {
  description = "The login server for the Azure Container Registry."
  value       = azurerm_container_registry.acr.login_server
}