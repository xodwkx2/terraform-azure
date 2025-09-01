terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      # 3.x 대 안정 버전 권장. 너무 최신 고정 시 예제 사용 중인 필드와 시차가 생길 수 있어요.
      version = "~> 3.100"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}