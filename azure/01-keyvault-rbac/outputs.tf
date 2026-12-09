output "resource_group_name" {
value = azurerm_resource_group.sc500_lab.name
}

output "key_vault_name" {
value = azurerm_key_vault.sec_kv.name
}

output "managed_identity_client_id" {
value = azurerm_user_assigned_identity.app_identity.client_id
}
