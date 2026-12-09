# The identity itself: an Azure resource in our RG. It can never hold a secret.
resource "azurerm_user_assigned_identity" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# Trust rules: "accept GitHub OIDC tokens whose sub matches exactly this".
# One per subject (e.g. main branch now, a prod environment later).
resource "azurerm_federated_identity_credential" "this" {
  for_each = var.github_subjects

  name                      = each.key
  user_assigned_identity_id = azurerm_user_assigned_identity.this.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = each.value
}

# Authorization: what the identity may do once logged in (least privilege).
resource "azurerm_role_assignment" "this" {
  for_each = var.role_assignments

  scope                            = each.value.scope
  role_definition_name             = each.value.role
  principal_id                     = azurerm_user_assigned_identity.this.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
  condition                        = each.value.condition # null = no condition (unchanged)
  condition_version                = each.value.condition_version
}
