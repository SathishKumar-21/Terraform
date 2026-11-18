output "cluster_name" {
  value = module.aks.cluster_name
}

output "node_resource_group" {
  value = module.aks.node_resource_group
}

output "get_credentials_command" {
  value = "az aks get-credentials --resource-group ${data.azurerm_resource_group.main.name} --name ${module.aks.cluster_name}"
}
