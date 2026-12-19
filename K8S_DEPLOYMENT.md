# Week 11 Containerization & Kubernetes Deployment Evidence

Fill out every field below after deploying `ccd-cloud-deployment` (3 replicas) on **minikube** and/or **AWS EKS**, testing self-healing, and cleaning up the cluster.

- **Student Name:** TODO
- **Student ID:** TODO
- **Cluster Type Used:** TODO (minikube / AWS EKS)
- **Container Image Built:** TODO (e.g., <username>/ccd-k8s-app:v1)
- **Pods Running (`kubectl get pods`):** TODO (paste 3/3 Running output)
- **Self-Healing Verified (`kubectl delete pod`):** TODO (describe replacement pod created)
- **Cleanup Confirmed (`minikube stop` / `eksctl delete cluster`):** TODO (Yes/No)

## Reflection & Observations
1. TODO: Explain the difference between a Docker container (`docker run`) and a Kubernetes `Deployment` with `replicas: 3`.
2. TODO: Explain why `livenessProbe` and `readinessProbe` target `/health` on port `8000`.
3. TODO: Describe what happened to the pod hostname on `/` when you refreshed or deleted a pod.
4. TODO: Compare local `minikube` vs. managed **AWS EKS** (CaaS) for cost and operational management.
5. TODO: Confirm how you verified cluster cleanup so no AWS EKS charges remain.
