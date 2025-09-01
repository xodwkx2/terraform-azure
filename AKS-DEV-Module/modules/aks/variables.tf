variable "rg_name"            { type = string }
variable "location"           { type = string }
variable "cluster_name"       { type = string }
variable "dns_prefix"         { type = string }
variable "kubernetes_version" { type = string }
variable "node_count"         { type = number }
variable "node_vm_size"       { type = string }
variable "subnet_id"          { type = string }
variable "service_cidr"       { type = string }
variable "dns_service_ip"     { type = string }

# 모듈 간 의존성 위해 monitor 모듈에서 만든 LAW를 주입
variable "log_analytics_workspace_id" {
  type = string
}