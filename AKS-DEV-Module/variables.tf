variable "rg_name" {
  description = "이미 존재하는 리소스 그룹 이름"
  type        = string
  default     = "RG-DEV"
}

variable "vnet_name" {
  description = "이미 존재하는 VNet 이름"
  type        = string
  default     = "vnet-dev"
}

variable "location" {
  description = "리소스 위치. 기존 RG 위치를 우선 사용하며, 필요시 override"
  type        = string
  default     = null
}

variable "subnet_name" {
  description = "AKS용 새 Subnet 이름"
  type        = string
  default     = "snet-aks"
}

variable "subnet_prefix" {
  description = "AKS용 새 Subnet CIDR"
  type        = string
  default     = "10.100.17.0/24"
}

variable "cluster_name" {
  type        = string
  default     = "aks-dev"
}

variable "dns_prefix" {
  type        = string
  default     = "aks-dev"
}

variable "kubernetes_version" {
  description = "주(또는 부)버전. 예: 1.28 또는 1.28.10"
  type        = string
  default     = "1.28"
}

variable "default_node_count" {
  type        = number
  default     = 2
}

variable "default_node_vm_size" {
  description = "2 vCPU : 4 GiB 비율 원하셔서 Standard_F2s_v2 채택"
  type        = string
  default     = "Standard_F2s_v2"
}

variable "service_cidr" {
  description = "AKS Service CIDR (VNet과 겹치면 안 됨)"
  type        = string
  default     = "10.123.0.0/16"
}

variable "dns_service_ip" {
  description = "Service CIDR 안의 DNS IP"
  type        = string
  default     = "10.123.0.10"
}

variable "enable_managed_prometheus" {
  description = "Azure Monitor(Managed Prometheus) 셋업을 시도할지 여부"
  type        = bool
  default     = true
}