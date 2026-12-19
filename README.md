# ☸️ CCD Week 11 Interactive Lab: Virtualization, Docker & Kubernetes (minikube / AWS EKS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [██████████████████] Step 3 of 3 (Final Step)
```

---

## 🚀 Step 3: Deploy to Kubernetes (`minikube` or AWS EKS) & Prove Self-Healing

### Option A: Local Cluster with `minikube` (Free, Zero AWS Cost)
```bash
minikube start
eval $(minikube docker-env)          # Or push to Docker Hub / ECR
docker build -t ccd-k8s-app:v1 .

kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods
minikube service ccd-cloud-service
```

### Option B: Cloud Cluster on AWS EKS (Optional)
> [!WARNING]
> **Cost Alert:** AWS EKS costs ~$0.10/hour and is NOT covered by the Free Tier. Run `eksctl delete cluster` immediately after testing!
```bash
docker push <YOUR_DOCKERHUB_USERNAME>/ccd-k8s-app:v1
eksctl create cluster --name ccd-k8s-cluster --region us-east-1 --node-type t3.micro --nodes 2
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get svc ccd-cloud-service
```

### Test Kubernetes Self-Healing
```bash
# Delete 1 running pod and immediately watch Kubernetes recreate it to maintain 3/3 replicas:
kubectl delete pod <POD_NAME>
kubectl get pods
```

### Cleanup
* `minikube stop` (or `eksctl delete cluster --name ccd-k8s-cluster --region us-east-1` if you used EKS).

### Record Evidence & Push
1. Fill out every `TODO` in [`K8S_DEPLOYMENT.md`](K8S_DEPLOYMENT.md).
2. Commit and push to `main`:
   ```bash
   git add K8S_DEPLOYMENT.md
   git commit -m "docs(step3): record Week 11 Kubernetes deployment & self-healing evidence"
   git push origin main
   ```
3. Pull `main` when Actions completes!
