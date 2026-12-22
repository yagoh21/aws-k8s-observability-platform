variable "aws_region" {
  description = "Região AWS onde os recursos do laboratório serão provisionados"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Nome do ambiente (ex.: dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Prefixo padrão para nomeação de recursos"
  type        = string
  default     = "k8s-observability"
}
