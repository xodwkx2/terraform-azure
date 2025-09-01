# main.tf - AKS 배포 (단일 파일)
terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# 기존 리소스 그룹 참조
data "azurerm_resource_group" "existing" {
  name = "RG-DEV"
}

# 기존 VNet 참조
data "azurerm_virtual_network" "existing" {
  name                = "vnet-dev"
  resource_group_name = data.azurerm_resource_group.existing.name
}

# AKS용 새 서브넷 생성
resource "azurerm_subnet" "aks" {
  name                 = "aks-subnet"
  resource_group_name  = data.azurerm_resource_group.existing.name
  virtual_network_name = data.azurerm_virtual_network.existing.name
  address_prefixes     = ["10.100.17.0/24"]
}

# AKS 클러스터 생성
resource "azurerm_kubernetes_cluster" "main" {
  name                = "aks-dev"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  dns_prefix          = "aks-dev"
  kubernetes_version  = "1.28.5"

  default_node_pool {
    name           = "default"
    node_count     = 2
    vm_size        = "Standard_D2s_v3"
    vnet_subnet_id = azurerm_subnet.aks.id
    max_pods       = 30
    os_disk_size_gb = 100
  }

  network_profile {
    network_plugin     = "azure"
    service_cidr       = "10.123.0.0/16"
    dns_service_ip     = "10.123.0.10"
    load_balancer_sku  = "standard"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# 네트워크 기여자 역할 할당
resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = data.azurerm_virtual_network.existing.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.main.identity[0].principal_id
}

# 출력
output "cluster_name" {
  value = azurerm_kubernetes_cluster.main.name
}

output "cluster_fqdn" {
  value = azurerm_kubernetes_cluster.main.fqdn
}

output "kubectl_command" {
  value = "az aks get-credentials --resource-group ${data.azurerm_resource_group.existing.name} --name ${azurerm_kubernetes_cluster.main.name}"
}