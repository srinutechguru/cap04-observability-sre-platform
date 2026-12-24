What This Project Is & Real-Time Use Cases
What it does: Implements Monitoring as Code (MaC)—storing Prometheus scrape configs, PromQL alert rules (InstanceDown, HighCpuUsage), Alertmanager routing, and Kubernetes PrometheusRule CRDs in Git. CI validates every config with ephemeral promtool and amtool containers before bundling to Nexus, building the custom image (srinutechguru/cap04-prom-config:v1.0.0), scanning with Trivy, and promoting across 6 environments (dev → prod).

Real-Time Use Cases:

Cluster-wide Kubernetes SLO/SLI dashboards in Grafana (:3000).

Automated paging for InstanceDown, HighCpuUsage, and PodCrashLooping.

Git-versioned alert routing to Slack (#srinutechguru-cicd), Email, or PagerDuty.

Repeatable kube-prometheus-stack Helm deployments on AWS EKS via Terraform.



Local (feature branch -> main) ──▶ GitHub (srinutechguru/cap04-observability-sre-platform)
                                            │
                                            ▼ (Webhook / Poll)
                              Jenkins Controller (:8080)
  ┌─────────────────────────────────────────┼─────────────────────────────────────────┐
  │ 1. Checkout & promtool / amtool Checks  │ 2. SonarQube SAST (:9000) + Quality Gate│
  │ 3. Archive Bundle to Nexus (:8081)      │ 4. Build Custom Prom Image + Trivy      │
  │ 5. Push to Docker Hub (srinutechguru/*) │ 6. Kustomize (dev→qa→perf→uat→pre-prod→ │
  │                                         │    prod) + ArgoCD ApplicationSet        │
  └─────────────────────────────────────────┴─────────────────────────────────────────┘
                                            │
        ┌───────────────────────────────────┴───────────────────────────────────┐
        ▼                                                                       ▼
Method 1: Local Mac mini (OrbStack + KinD CKA)            Method 2: AWS Cloud (Terraform IaC)
  ├── Terraform (kubernetes provider: 6 namespaces)         ├── Terraform (Helm: kube-prometheus-stack)
  ├── Prometheus (:9090) | Alertmanager (:9093)             ├── AWS ALB Ingress for Grafana (:3000)
  └── Grafana (:3000)    | Node Exporter (:9100)            └── Custom PrometheusRule CRDs on EKS


cap04-observability-sre-platform/
├── terraform/
│   ├── method1-local-kind/
│   │   ├── versions.tf
│   │   ├── main.tf
│   │   └── outputs.tf
│   └── method2-aws-eks/
│       ├── versions.tf
│       ├── variables.tf
│       ├── monitoring.tf
│       └── outputs.tf
├── prometheus/
│   ├── prometheus.yml
│   ├── alertrules.yml
│   └── Dockerfile
├── alertmanager/
│   └── alertmanager.yml
├── k8s/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   └── prometheus-rules.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/kustomization.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/kustomization.yaml
│       └── prod/
│           ├── kustomization.yaml
│           └── grafana-ingress-alb.yaml
├── argocd/
│   └── applicationset.yaml
├── scripts/
│   ├── build-and-load.sh
│   ├── promote.sh
│   ├── validate.sh
│   └── autofix.sh
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── aws_terraform_execution_validation.txt
│   ├── jenkins_instructions_execution_validation.txt
│   └── jenkins.gitops_instructions_execution_validation.txt
├── sonar-project.properties
├── .env.example
├── .gitignore
├── .gitignore.example
├── Jenkinsfile
├── Jenkinsfile.gitops
└── README.md


# cap04-observability-sre-platform

Production-grade **Enterprise Observability, SLO & Alerting Platform** powered by **Prometheus (`:9090`)**, **Grafana (`:3000`)**, **Alertmanager (`:9093`)**, and **Node Exporter (`:9100`)**, provisioned with **Terraform** (**Method 1: Local KinD `cka`** and **Method 2: AWS EKS Helm `kube-prometheus-stack`**), validated in CI with **`promtool`/`amtool`**, and promoted across **6 Kustomize environments (`dev` → `prod`)** with **ArgoCD `ApplicationSet`**.

## Quick Start (Method 1: Local Validation & KinD)
```bash
cp .env.example .env
chmod +x scripts/*.sh
./scripts/autofix.sh
./scripts/validate.sh
cd terraform/method1-local-kind && terraform init && terraform apply -auto-approve && cd ../..
kubectl apply -k k8s/overlays/dev
