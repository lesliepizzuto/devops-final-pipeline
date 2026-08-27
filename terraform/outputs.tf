output "namespace_created" {
  description = "Namespace creado por Terraform"
  value       = kubernetes_namespace.devops.metadata[0].name
}