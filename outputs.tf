# outputs.tf
# Outputs exibem informações úteis após o terraform apply.

output "namespace_deps" {
  description = "Namespace das dependências"
  value       = kubernetes_namespace.openmetadata_deps.metadata[0].name
}

output "namespace_app" {
  description = "Namespace da aplicação"
  value       = kubernetes_namespace.openmetadata_app.metadata[0].name
}

output "openmetadata_deps_status" {
  description = "Status da release das dependências"
  value       = helm_release.openmetadata_deps.status
}

output "openmetadata_status" {
  description = "Status da release do OpenMetadata"
  value       = helm_release.openmetadata.status
}

output "access_instructions" {
  description = "Como acessar o OpenMetadata"
  value       = <<-EOT

    ═══════════════════════════════════════════════════
    OpenMetadata instalado com sucesso!

    Para acessar a interface web, execute em outro terminal:
    kubectl port-forward service/${var.release_name_app} 8585:8585 -n ${kubernetes_namespace.openmetadata_app.metadata[0].name}

    Depois abra: http://localhost:8585

    Credenciais padrão:
      Usuário: admin
      Senha:   admin
    ═══════════════════════════════════════════════════
  EOT
}
