# Log Analytics Workspace (Container insights용)
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-aks-${replace(var.rg_name, "/[^a-zA-Z0-9-]/", "")}"
  location            = var.location
  resource_group_name = var.rg_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# AKS 진단 로그/메트릭을 LAW로 (제어평면 로그 등)
resource "azurerm_monitor_diagnostic_setting" "aks_to_law" {
  name                       = "dset-aks-law"
  target_resource_id         = var.aks_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log { category = "kube-apiserver" }
  enabled_log { category = "kube-audit" }
  enabled_log { category = "kube-controller-manager" }
  enabled_log { category = "kube-scheduler" }
  enabled_log { category = "cluster-autoscaler" }
  metric      { 
    category = "AllMetrics"
    enabled = true
  }
}

# ───────────────────────────────────────────────────────────────────────────────
# (옵션) Azure Monitor Workspace + Managed Prometheus (권장)
#  - Azure Monitor Workspace는 Managed Prometheus(시계열 메트릭 저장)에 필요
#  - DCR(Data Collection Rule)로 AKS → AMW에 Microsoft-PrometheusMetrics 스트림 전송
#  - DCRA로 AKS 리소스에 DCR 연결
#  주: 프로바이더 버전에 따라 필드가 다를 수 있어 최신 azurerm 3.1xx 권장
# ───────────────────────────────────────────────────────────────────────────────

resource "azurerm_monitor_workspace" "amw" {
  count               = var.enable_managed_prom ? 1 : 0
  name                = "amw-aks-${replace(var.rg_name, "/[^a-zA-Z0-9-]/", "")}"
  location            = var.location
  resource_group_name = var.rg_name
}

# DCR: Prometheus Metrics 수집 정의
resource "azurerm_monitor_data_collection_rule" "prom" {
  count               = var.enable_managed_prom ? 1 : 0
  name                = "dcr-aks-prom"
  resource_group_name = var.rg_name
  location            = var.location

  # 데이터 소스 정의
  data_sources {
    prometheus_forwarder {
      name    = "pfw"
      streams = ["Microsoft-PrometheusMetrics"]
    }
  }

  # 데이터 플로우 정의
  data_flow {
    streams      = ["Microsoft-PrometheusMetrics"]
    destinations = ["amw"]
  }

  # 목적지 정의
  destinations {
    log_analytics {
      name               = "amw"
      workspace_resource_id = azurerm_log_analytics_workspace.law.id
    }
  }
}


# DCR Association: AKS 리소스에 위 DCR을 연결
resource "azurerm_monitor_data_collection_rule_association" "prom_to_aks" {
  count                  = var.enable_managed_prom ? 1 : 0
  name                   = "dcra-aks-prom"
  target_resource_id     = var.aks_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.prom[0].id
}