# variables.tf
# Variáveis tornam o código reutilizável e evitam "magic strings".
# Senhas e credenciais são marcadas como sensitive para não aparecerem em logs.

# ─── Kubeconfig ──────────────────────────────────────────────────────

variable "kubeconfig_path" {
  description = "Caminho para o arquivo kubeconfig"
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Contexto do kubectl a ser usado"
  type        = string
  default     = "minikube"
}

# ─── Namespaces ──────────────────────────────────────────────────────

variable "namespace_deps" {
  description = "Namespace para as dependências do OpenMetadata"
  type        = string
  default     = "openmetadata-deps"
}

variable "namespace_app" {
  description = "Namespace para a aplicação OpenMetadata"
  type        = string
  default     = "openmetadata"
}

# ─── Release Names ───────────────────────────────────────────────────
# Centralizar o nome da release aqui evita quebrar as referências DNS
# quando alguém decide renomear a release em um só lugar.

variable "release_name_deps" {
  description = "Nome da release Helm das dependências"
  type        = string
  default     = "openmetadata"
}

variable "release_name_app" {
  description = "Nome da release Helm da aplicação"
  type        = string
  default     = "openmetadata"
}

# ─── Versões dos charts ──────────────────────────────────────────────

variable "openmetadata_chart_version" {
  description = "Versão do chart Helm do OpenMetadata"
  type        = string
  default     = "1.4.0"
}

variable "openmetadata_deps_chart_version" {
  description = "Versão do chart de dependências"
  type        = string
  default     = "1.4.0"
}

variable "airflow_image_tag" {
  description = "Tag da imagem do Airflow/Ingestion (deve ser compatível com o chart version)"
  type        = string
  default     = "1.4.0"
}

# ─── Credenciais (sensitive) ─────────────────────────────────────────
# Defina estes valores em um arquivo terraform.tfvars (NÃO versionado)
# ou via variáveis de ambiente TF_VAR_mysql_root_password etc.

variable "mysql_root_password" {
  description = "Senha do root do MySQL"
  type        = string
  sensitive   = true
  default     = "password"
}

variable "mysql_username" {
  description = "Usuário do MySQL para o OpenMetadata"
  type        = string
  default     = "openmetadata_user"
}

variable "mysql_password" {
  description = "Senha do usuário do MySQL"
  type        = string
  sensitive   = true
  default     = "openmetadata_password"
}

variable "mysql_database" {
  description = "Nome do banco de dados do OpenMetadata"
  type        = string
  default     = "openmetadata_db"
}

variable "airflow_admin_user" {
  description = "Usuário admin do Airflow"
  type        = string
  default     = "admin"
}

variable "airflow_admin_password" {
  description = "Senha do admin do Airflow"
  type        = string
  sensitive   = true
  default     = "admin"
}
