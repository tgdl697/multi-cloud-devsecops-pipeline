terraform {
required_version = ">= 1.5.0"
required_providers {
azurerm = {
  source  = "hashicorp/azurerm"
  version = "~> 4.0"
}
random = {
  source  = "hashicorp/random"
  version = "~> 3.6"
}
}
}

provider "azurerm" {
features {
key_vault {
  purge_soft_delete_on_destroy    = true
  recover_soft_deleted_key_vaults = true
}
}
}

data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
length  = 6
upper   = false
special = false
}

resource "azurerm_resource_group" "sc500_lab" {
name     = "rg-sc500-keyvault-lab-uks"
location = "uksouth"

tags = {
Project     = "DevSecOps-Portfolio"
Certification = "SC-500"
Environment = "Lab"
}
}

resource "azurerm_user_assigned_identity" "app_identity" {
name                = "id-sc500-app-${random_string.suffix.result}"
resource_group_name = azurerm_resource_group.sc500_lab.name
location            = azurerm_resource_group.sc500_lab.location
tags                = azurerm_resource_group.sc500_lab.tags
}

resource "azurerm_key_vault" "sec_kv" {
name                       = "kv-sc500-${random_string.suffix.result}"
location                   = azurerm_resource_group.sc500_lab.location
resource_group_name        = azurerm_resource_group.sc500_lab.name
tenant_id                  = data.azurerm_client_config.current.tenant_id
sku_name                   = "standard"
rbac_authorization_enabled = true
soft_delete_retention_days = 7
purge_protection_enabled   = true
network_acls {
  default_action = "Deny"
  bypass         = "AzureServices"
  ip_rules       = []
}

tags = azurerm_resource_group.sc500_lab.tags
}

resource "azurerm_role_assignment" "lab_user_kv_secrets_officer" {
scope                = azurerm_key_vault.sec_kv.id
role_definition_name = "Key Vault Secrets Officer"
principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "app_identity_kv_secrets_user" {
scope                = azurerm_key_vault.sec_kv.id
role_definition_name = "Key Vault Secrets User"
principal_id         = azurerm_user_assigned_identity.app_identity.principal_id
}
