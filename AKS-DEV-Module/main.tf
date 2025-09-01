# 기존 RG 조회
data "azurerm_resource_group" "rg" {
  name = var.rg_name
}

# 지역 통일
locals {
  location = coalesce(var.location, data.azurerm_resource_group.rg.location)
}

# ── 네트워크(기존 VNet + 새 Subnet)
module "network" {
  source           = "./modules/network"
  rg_name          = var.rg_name
  vnet_name        = var.vnet_name
  subnet_name      = var.subnet_name
  subnet_prefix    = var.subnet_prefix
}

# ── AKS
module "aks" {
  source              = "./modules/aks"
  rg_name             = var.rg_name
  location            = local.location
  cluster_name        = var.cluster_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version
  node_count          = var.default_node_count
  node_vm_size        = var.default_node_vm_size
  subnet_id           = module.network.subnet_id
  service_cidr        = var.service_cidr
  dns_service_ip      = var.dns_service_ip

  # LA Workspace는 monitor 모듈에서 만듭니다. 의존성 순서 위해 뒤에서 참조.
  log_analytics_workspace_id = module.monitor.la_workspace_id
}

# ── 모니터링(Log Analytics + Diagnostic + (옵션) Managed Prometheus)
module "monitor" {
  source               = "./modules/monitor"
  rg_name              = var.rg_name
  location             = local.location
  aks_id               = module.aks.cluster_id
  enable_managed_prom  = var.enable_managed_prometheus
}