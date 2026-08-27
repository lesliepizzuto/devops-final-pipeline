variable "namespace" {
  description = "Namespace donde se desplegarán los recursos"
  type        = string
  default     = "default"
}

variable "app_name" {
  description = "Nombre de la aplicación"
  type        = string
  default     = "devops-final-app"
}

variable "replicas" {
  description = "Cantidad inicial de réplicas"
  type        = number
  default     = 2
}