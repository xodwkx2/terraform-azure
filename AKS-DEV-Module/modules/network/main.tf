# 기존 RG/VNet 조회
data "azurerm_resource_group" "rg" {
  name = var.rg_name
}

data "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  resource_group_name = data.azurerm_resource_group.rg.name
}

# AKS용 새 Subnet
resource "azurerm_subnet" "aks" {
  name                 = var.subnet_name
  resource_group_name  = data.azurerm_resource_group.rg.name
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_prefix]

  # Azure CNI v2(Cilium)에서도 delegations 불필요. 필요한 경우 주석 해제
  # delegation {
  #   name = "aksDelegation"
  #   service_delegation {
  #     name = "Microsoft.ContainerService/managedClusters"
  #     actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
  #   }
  # }
}