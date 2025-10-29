# iac/variables.tf

variable "resource_prefix" {
  description = "A short prefix used for naming all Azure resources."
  type        = string
  default     = "opsmasterdemo"
}

variable "azure_region" {
  description = "The Azure region where resources will be deployed."
  type        = string
  default     = "East US"
}

variable "acr_image_tag" {
  description = "The tag applied to the Docker images pushed to ACR."
  type        = string
  # This tag will be dynamically set by the Azure DevOps pipeline run ID or commit SHA
  default     = "latest" 
}