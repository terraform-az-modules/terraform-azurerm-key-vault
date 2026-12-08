provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## Key Vault - minimum call with placeholder IDs. Replace them with your own
## resource group, subnet and private DNS zone.
##-----------------------------------------------------------------------------
module "key-vault" {
  source               = "../../"
  name                 = "app"
  environment          = "test"
  location             = "canadacentral"
  resource_group_name  = "rg-app-test"
  subnet_id            = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-test/providers/Microsoft.Network/virtualNetworks/vnet-app-test/subnets/snet-app-test"
  private_dns_zone_ids = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-test/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
}
