resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.rg_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  # 기본 노드 풀
  default_node_pool {
    name                 = "system"
    node_count           = var.node_count
    vm_size              = var.node_vm_size # 2vCPU/4GiB인 Standard_F2s_v2 (요청 반영)
    vnet_subnet_id       = var.subnet_id
    os_disk_size_gb      = 100
    type                 = "VirtualMachineScaleSets"
    only_critical_addons_enabled = true
    max_pods             = 30
  }

  # 네트워크 설정 (Azure CNI / 표준 LB)
  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
    service_cidr      = var.service_cidr     # 예: 10.123.0.0/16 (VNet 10.100.0.0/16 과 불겹침)
    dns_service_ip    = var.dns_service_ip   # 예: 10.123.0.10
  }

  # 시스템 할당 ID
  identity {
    type = "SystemAssigned"
  }

  # 컨테이너 인사이트(OMS Agent) 활성화 + LAW 연결
  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# AKS가 Subnet을 관리할 권한 (필수 상황 잦음) - Subnet 스코프 권장
resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = var.subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.this.identity[0].principal_id
}