# Not secrets: store as GitHub repo *variables* in the docker repo.
output "docker_ci_client_id" {
  value = module.github_docker.client_id
}

output "tenant_id" {
  value = module.github_docker.tenant_id
}
