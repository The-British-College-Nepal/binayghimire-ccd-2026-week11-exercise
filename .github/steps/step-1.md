# ☸️ CCD Week 11 Interactive Lab: Virtualization, Docker & Kubernetes (minikube / AWS EKS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [██████░░░░░░░░░░░░] Step 1 of 3 (In Progress)
```

---

> [!IMPORTANT]
> ### 🏷️ Repository Creation & Naming Convention
> 1. Click **"Use this template"** ➡️ **"Create a new repository"**.
> 2. **Owner:** **`The-British-College-Nepal`** (or your own GitHub account).
> 3. **Repository Name:**
>    ```text
>    <your-name>-ccd-2026-week11-exercise
>    ```
> 4. **Visibility:** **Public** → click **"Create repository"**, then clone:
>    ```bash
>    git clone https://github.com/The-British-College-Nepal/<your-name>-ccd-2026-week11-exercise.git
>    cd <your-name>-ccd-2026-week11-exercise
>    ```

---

## 🎯 Lab Overview
In this **Virtualization & Containers-as-a-Service (CaaS)** lab, you will containerize a Python FastAPI diagnostic service (`app/main.py`), write Kubernetes `Deployment` & `Service` YAML manifests with 3 replicas and health probes, and test pod **self-healing** on `minikube` or **AWS EKS**.

---

## 📝 Step 1: Write the `Dockerfile` & Build Your Container Image

1. Run `./start_exercise.sh` (or create branch `feature/step1-dockerfile`).
2. Open [`Dockerfile`](Dockerfile) and complete it for [`app/main.py`](app/main.py):
   ```dockerfile
   FROM python:3.12-slim

   WORKDIR /app

   COPY app/requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt

   COPY app/main.py .

   EXPOSE 8000

   CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
   ```
3. **Build and test locally with Docker:**
   ```bash
   docker build -t ccd-k8s-app:v1 .
   docker run --rm -d -p 8000:8000 --name k8s-local-test ccd-k8s-app:v1
   curl http://localhost:8000/health
   docker stop k8s-local-test
   ```
4. **Validate Step 1:**
   ```bash
   python3 tests/validate_k8s.py --step 1
   ```
5. **Commit, Merge to `main` & Push:**
   ```bash
   git add Dockerfile
   git commit -m "feat(step1): complete Dockerfile for FastAPI diagnostic service"
   git checkout main
   git merge feature/step1-dockerfile
   git push origin main
   ```
6. Pull `main` after GitHub Actions passes (it builds your Docker image in CI!) to unlock **Step 2**!
