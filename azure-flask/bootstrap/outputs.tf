output "storage_account_name" {
  value = azurerm_storage_account.tfstate.name
}

output "container_name" {
  value = azurerm_storage_container.tfstate.name
}

# Not secrets: store as GitHub variables in the Terraform repo.
output "tf_plan_client_id" {
  value = module.tf_plan.client_id
}

output "tf_apply_client_id" {
  value = module.tf_apply.client_id
}

output "tenant_id" {
  value = module.tf_plan.tenant_id
}
