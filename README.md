# ☸️ CCD Week 11 Interactive Lab: Virtualization, Docker & Kubernetes (minikube / AWS EKS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [████████████░░░░░░] Step 2 of 3 (In Progress)
```

---

## 🎉 Step 1 Complete! Now Write the Kubernetes Manifests (3 Replicas + Health Probes)

---

## 📝 Step 2: Complete `k8s/deployment.yaml` & `k8s/service.yaml`

1. Pull `main` and create your Step 2 branch:
   ```bash
   git pull origin main
   git checkout -b feature/step2-k8s-manifests
   ```
2. Update [`k8s/deployment.yaml`](k8s/deployment.yaml):
   * Set `replicas: 3`.
   * Set `image:` to `<YOUR_DOCKERHUB_USERNAME>/ccd-k8s-app:v1` (or `ccd-k8s-app:v1` for local `minikube` with `imagePullPolicy: IfNotPresent`).
   * Add `resources.requests` (`cpu: "100m"`, `memory: "128Mi"`) and `resources.limits` (`cpu: "250m"`, `memory: "256Mi"`).
   * Add `livenessProbe` and `readinessProbe` using `httpGet: { path: /health, port: 8000 }`.
3. Update [`k8s/service.yaml`](k8s/service.yaml):
   * Set `selector.app: ccd-cloud-app`.
   * Forward `port: 80` to `targetPort: 8000`.
4. **Validate Step 2 locally:**
   ```bash
   python3 tests/validate_k8s.py --step 2
   ```
5. **Commit, Merge to `main` & Push:**
   ```bash
   git add k8s/deployment.yaml k8s/service.yaml
   git commit -m "feat(step2): add 3-replica K8s Deployment with health probes and Service"
   git checkout main
   git merge feature/step2-k8s-manifests
   git push origin main
   ```
6. Pull `main` after GitHub Actions passes to unlock **Step 3 (Cluster Deployment & Self-Healing)**!
