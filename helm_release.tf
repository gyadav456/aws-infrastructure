resource "helm_release" "microservice-app" {
  name       = "microservice-app"
  chart      = "./KUbernetes deployment + observability/helm/microservice-app"
  namespace  = "default"
  create_namespace = true

  set {
    name  = "image.repository"
    value = "your-docker-username/microservice-app"
  }

  set {
    name  = "image.tag"
    value = "v1"
  }

  # Ensure the cluster is ready before deploying Helm charts
  depends_on = [module.eks]
}
