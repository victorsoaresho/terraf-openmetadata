# main.tf
# Aqui declaramos TODOS os recursos que queremos criar.

# ─────────────────────────────────────────────────────
# NAMESPACES
# ─────────────────────────────────────────────────────

resource "kubernetes_namespace" "openmetadata_deps" {
  metadata {
    name = var.namespace_deps

    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "environment"                  = "development"
    }
  }
}

resource "kubernetes_namespace" "openmetadata_app" {
  metadata {
    name = var.namespace_app

    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "environment"                  = "development"
    }
  }
}

# ─────────────────────────────────────────────────────
# DEPENDÊNCIAS DO OPENMETADATA
# (MySQL + Elasticsearch + Airflow)
# ─────────────────────────────────────────────────────
#
# Mudanças importantes em relação à versão anterior:
#
#  1. O atributo `repository` é gerenciado pelo próprio provider Helm.
#     Não precisamos mais do terraform_data com local-exec "helm repo add"
#     — que era não-idempotente e sem tratamento de erro.
#
#  2. Removido o `terraform_data.cleanup_airflow_configmap`. A causa raiz
#     do ConfigMap órfão era o `executor: KubernetesExecutor` no Airflow,
#     que é corrigido no deps-values.yaml (agora usa LocalExecutor).
#
#  3. Removido `atomic = true`. Ele forçava o desinstalar em qualquer falha,
#     deixando recursos de hooks órfãos. `cleanup_on_fail = true` sozinho
#     é suficiente: limpa recursos criados nesta tentativa sem desinstalar
#     toda a release em caso de falha parcial.

resource "helm_release" "openmetadata_deps" {
  name       = var.release_name_deps
  repository = "https://helm.open-metadata.org"
  chart      = "openmetadata-dependencies"
  version    = var.openmetadata_deps_chart_version
  namespace  = kubernetes_namespace.openmetadata_deps.metadata[0].name

  # templatefile() permite injetar variáveis sensíveis sem hardcode no YAML.
  values = [
    templatefile("${path.module}/helm-values/deps-values.yaml", {
      release_name           = var.release_name_deps
      mysql_root_password    = var.mysql_root_password
      mysql_username         = var.mysql_username
      mysql_password         = var.mysql_password
      mysql_database         = var.mysql_database
      airflow_image_tag      = var.airflow_image_tag
      airflow_admin_user     = var.airflow_admin_user
      airflow_admin_password = var.airflow_admin_password
    })
  ]

  timeout         = 600
  wait            = true
  cleanup_on_fail = true
}

# ─────────────────────────────────────────────────────
# APLICAÇÃO OPENMETADATA
# ─────────────────────────────────────────────────────

resource "helm_release" "openmetadata" {
  name       = var.release_name_app
  repository = "https://helm.open-metadata.org"
  chart      = "openmetadata"
  version    = var.openmetadata_chart_version
  namespace  = kubernetes_namespace.openmetadata_app.metadata[0].name

  values = [
    templatefile("${path.module}/helm-values/openmetadata-values.yaml", {
      # Montamos o host DNS dinamicamente a partir das variáveis — se o
      # namespace ou release name mudar, as referências continuam corretas.
      mysql_host         = "${var.release_name_deps}-mysql.${var.namespace_deps}.svc.cluster.local"
      elasticsearch_host = "${var.release_name_deps}-elasticsearch-master.${var.namespace_deps}.svc.cluster.local"
      airflow_host       = "${var.release_name_deps}-airflow-web.${var.namespace_deps}.svc.cluster.local"
      app_host           = "${var.release_name_app}.${var.namespace_app}.svc.cluster.local"

      mysql_username         = var.mysql_username
      mysql_password         = var.mysql_password
      mysql_database         = var.mysql_database
      airflow_admin_user     = var.airflow_admin_user
      airflow_admin_password = var.airflow_admin_password
    })
  ]

  timeout         = 300
  wait            = true
  cleanup_on_fail = true

  # O app só pode subir depois que as dependências estiverem prontas.
  # (O depends_on explícito é redundante aqui porque o helm_release já
  #  tem wait = true no deps, mas deixamos para documentar a intenção.)
  depends_on = [
    helm_release.openmetadata_deps
  ]
}
