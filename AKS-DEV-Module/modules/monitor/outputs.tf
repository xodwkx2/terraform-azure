output "la_workspace_id" {
  value = azurerm_log_analytics_workspace.law.id
}

output "amw_id" {
  value = try(azurerm_monitor_workspace.amw[0].id, null)
}