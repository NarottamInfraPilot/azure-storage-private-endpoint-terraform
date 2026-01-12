locals {
  # Note: `var.prefix` must be lowercase and contain only letters and numbers for storage account naming.
  storage_account_name = substr("${lower(var.prefix)}${random_id.suffix.hex}", 0, 24)
}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name != "" ? var.resource_group_name : "${var.prefix}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "vnet" {
  name                = "${var.prefix}-vnet"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  address_space       = ["10.0.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "private_endpoint_subnet" {
  name                 = "${var.prefix}-pe-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  # Note: Some provider versions do not expose an explicit argument to disable
  # private endpoint network policies on a subnet. Ensure your provider version
  # supports this feature; otherwise set it manually in the Azure portal or
  # upgrade the `azurerm` provider and re-run `terraform init -upgrade`.
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "azurerm_storage_account" "storage" {
  name                     = local.storage_account_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "GRS"

  min_tls_version = "TLS1_2"

  network_rules {
    default_action = "Deny"
  }

  public_network_access_enabled = false
  tags                          = var.tags
}

resource "azurerm_private_endpoint" "storage_pe" {
  name                = "${var.prefix}-storage-pe"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "${var.prefix}-storage-psc"
    private_connection_resource_id = azurerm_storage_account.storage.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  tags = var.tags

  depends_on = [azurerm_storage_account.storage]
}

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "vnet_link" {
  name                  = "${var.prefix}-dnslink"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled  = false

  depends_on = [azurerm_virtual_network.vnet]
}

/*
  Note: `azurerm_private_dns_zone_group` is not available in all `azurerm`
  provider versions. If your provider supports it, you can re-add the
  `azurerm_private_dns_zone_group` resource to associate the Private DNS
  Zone with the Private Endpoint. Otherwise the `azurerm_private_dns_zone`
  + `azurerm_private_dns_zone_virtual_network_link` will provide name
  resolution from the VNet; you may optionally create DNS A records pointing
  at the private endpoint NIC IPs after the endpoint is created.
*/
