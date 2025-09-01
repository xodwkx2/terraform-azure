variable "rg_name"  { type = string }
variable "location" { type = string }
variable "aks_id"   { type = string }

variable "enable_managed_prom" {
  type    = bool
  default = true
}