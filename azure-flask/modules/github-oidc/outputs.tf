output "client_id" {
  description = "Used by azure/login as client-id (not a secret)"
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  description = "Object ID of the identity's service principal (what RBAC assigns to)"
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "tenant_id" {
  value = azurerm_user_assigned_identity.this.tenant_id
}
