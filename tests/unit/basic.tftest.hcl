mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000000"
      object_id       = "11111111-1111-1111-1111-111111111111"
      subscription_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_resource "azurerm_key_vault" {
    defaults = {
      id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-app-test/providers/Microsoft.KeyVault/vaults/app-test-canadacentral-kv"
    }
  }
}

variables {
  name                 = "app"
  environment          = "test"
  location             = "canadacentral"
  resource_group_name  = "rg-app-test"
  subnet_id            = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-app-test/providers/Microsoft.Network/virtualNetworks/vnet-app-test/subnets/snet-app-test"
  private_dns_zone_ids = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-app-test/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
}

run "defaults" {
  command = plan

  assert {
    condition     = length(azurerm_key_vault.key_vault) == 1
    error_message = "One Key Vault is expected with default inputs."
  }

  assert {
    condition     = azurerm_key_vault.key_vault[0].public_network_access_enabled == false
    error_message = "Public network access must be off by default."
  }

  assert {
    condition     = azurerm_key_vault.key_vault[0].rbac_authorization_enabled == true
    error_message = "RBAC authorization must be on by default."
  }

  assert {
    condition     = length(azurerm_private_endpoint.pep) == 1
    error_message = "The private endpoint is on by default."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.az_monitor_diag) == 0
    error_message = "Diagnostic settings are off by default."
  }
}

run "access_policies" {
  command = plan

  variables {
    enable_rbac_authorization = false
    enable_access_policies    = true
    access_policies = {
      app = {
        tenant_id          = "00000000-0000-0000-0000-000000000000"
        object_id          = "11111111-1111-1111-1111-111111111111"
        key_permissions    = ["Get", "List"]
        secret_permissions = ["Get", "List"]
      }
    }
  }

  assert {
    condition     = azurerm_key_vault.key_vault[0].rbac_authorization_enabled == false
    error_message = "RBAC authorization must be off when access policies are used."
  }

  assert {
    condition     = length(azurerm_key_vault.key_vault[0].access_policy) == 1
    error_message = "One access policy is expected."
  }
}

run "diagnostics" {
  command = plan

  variables {
    diagnostic_setting_enable  = true
    log_analytics_workspace_id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-app-test/providers/Microsoft.OperationalInsights/workspaces/log-app-test"
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.az_monitor_diag) == 1
    error_message = "Diagnostic settings for the Key Vault are expected."
  }
}

run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(azurerm_key_vault.key_vault) == 0 && length(azurerm_private_endpoint.pep) == 0
    error_message = "No resources are expected when enabled = false."
  }
}
