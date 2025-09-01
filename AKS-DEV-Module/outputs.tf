output "subnet_id" {
  value = module.network.subnet_id
}

output "cluster_name" {
  value = module.aks.cluster_name
}

output "cluster_fqdn" {
  value = module.aks.cluster_fqdn
}

output "kubeconfig_cmd" {
  value = "az aks get-credentials --resource-group ${var.rg_name} --name ${module.aks.cluster_name}"
}

output "la_workspace_id" {
  value = module.monitor.la_workspace_id
}

output "amw_id" {
  description = "Azure Monitor Workspace (Managed Prometheus 저장소). enable_managed_prometheus=false면 null"
  value       = module.monitor.amw_id
}