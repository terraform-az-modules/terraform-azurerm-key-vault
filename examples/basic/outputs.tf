output "id" {
  value       = module.key-vault.id
  description = "The ID of the Key Vault."
}

output "vault_uri" {
  value       = module.key-vault.vault_uri
  description = "The URI of the Key Vault."
}
