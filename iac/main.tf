# iac/main.tf

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

locals {
  prefix   = var.resource_prefix
  location = var.azure_region
  # Image names format: <acr-login-server>/<app-name>:<tag>
  acr_base_url = azurerm_container_registry.acr.login_server
}

# 1. Base Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "${local.prefix}-rg"
  location = local.location
}

# 2. Azure Container Registry (ACR) - To store our images
resource "azurerm_container_registry" "acr" {
  name                = "${local.prefix}acr"
  resource_group_name = azurerm_resource_group.rg.name
  location            = local.location
  sku                 = "Basic"
  # Enabled for simple pipeline access, but often disabled in production
  admin_enabled       = true
}

# 3. Azure Container Apps Environment - The shared hosting environment
resource "azurerm_container_app_environment" "env" {
  name                = "${local.prefix}-env"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  # Uses the ACR as the image source, leveraging the managed identity created by ACA
  container_registry {
    server   = local.acr_base_url
    identity = azurerm_container_app_environment.env.identity[0].principal_id
  }

  # Enable the system assigned identity for ACR access
  identity {
    type = "SystemAssigned"
  }
}

# --- 4. Deploy the Three Container Apps (Microservices) ---

# 4.1. The NGINX Reverse Proxy Container App
resource "azurerm_container_app" "nginx_proxy" {
  name                         = "nginx-proxy-container"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  
  template {
    container {
      name   = "nginx-proxy"
      # Image built in CI pipeline
      image  = "${local.acr_base_url}/nginx-proxy:${var.acr_image_tag}"
      cpu    = 0.5
      memory = "1.0Gi"
      # Must match EXPOSE 80 in Dockerfile
      port_mapping {
        external_port = 80
        internal_port = 80
      }
    }
  }

  # Enable external access (Ingress) only on the Nginx proxy
  ingress {
    external_enabled = true
    target_port      = 80
    transport        = "Auto" # Auto selects HTTP/2 or HTTP/1
    # Allow communication from other container apps inside the environment
    allow_insecure_connections = false 
  }
}

# 4.2. Application 1 Container App
resource "azurerm_container_app" "app1" {
  name                         = "app1-container"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  
  template {
    container {
      name   = "app1"
      image  = "${local.acr_base_url}/app1:${var.acr_image_tag}"
      cpu    = 0.5
      memory = "1.0Gi"
      port_mapping {
        external_port = 8081
        internal_port = 8081
      }
    }
  }
  
  # Crucial: Disable external access, only allow internal traffic from Nginx
  ingress {
    external_enabled = false
    target_port      = 8081
    transport        = "Auto"
  }
}

# 4.3. Application 2 Container App
resource "azurerm_container_app" "app2" {
  name                         = "app2-container"
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"
  
  template {
    container {
      name   = "app2"
      image  = "${local.acr_base_url}/app2:${var.acr_image_tag}"
      cpu    = 0.5
      memory = "1.0Gi"
      port_mapping {
        external_port = 8082
        internal_port = 8082
      }
    }
  }

  # Crucial: Disable external access, only allow internal traffic from Nginx
  ingress {
    external_enabled = false
    target_port      = 8082
    transport        = "Auto"
  }
}