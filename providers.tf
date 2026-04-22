# providers.tf
# Aqui declaramos quais "plugins" o Terraform precisa baixar.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    # Provider para criar recursos no Kubernetes
    # Constraint apertado (~> 2.38.0) permite apenas patches — evita breaking changes
    # em minor versions que poderiam chegar com "~> 2.25".
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38.0"
    }

    # Provider para instalar charts Helm via Terraform
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.17.0"
    }
  }
}

# Configura o provider Kubernetes para usar o contexto do Minikube
provider "kubernetes" {
  config_path    = var.kubeconfig_path
  config_context = var.kube_context
}

# Configura o provider Helm para usar o mesmo contexto
provider "helm" {
  kubernetes {
    config_path    = var.kubeconfig_path
    config_context = var.kube_context
  }
}
