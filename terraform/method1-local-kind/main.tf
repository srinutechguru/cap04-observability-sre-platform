locals {
  environments = toset(["dev", "qa", "perf", "uat", "pre-prod", "prod"])
}

resource "kubernetes_namespace" "cap04_envs" {
  for_each = local.environments

  metadata {
    name = "cap04-${each.key}"
    labels = {
      project     = "cap04-observability"
      environment = each.key
      managed-by  = "terraform"
      owner       = "srinutechguru"
    }
  }
}
