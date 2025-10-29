# iac/backend.tf

backend "azurerm" {
  # Resource Group where the Storage Account is located
  resource_group_name  = "tfstate-rg-opsmaster"   
  # The globally unique name of your Storage Account
  storage_account_name = "tfstatedemoacc123456"   
  # The container inside the storage account
  container_name       = "tfstate"
  # The path/key for this project's state file
  key                  = "nginx-proxy-project.tfstate"
}