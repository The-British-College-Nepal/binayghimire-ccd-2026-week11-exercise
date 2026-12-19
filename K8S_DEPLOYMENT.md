# Week 11 Containerization & Kubernetes Deployment Evidence

This document records the deployment of the `ccd-cloud-deployment` workload (3 replicas) on a local **minikube** cluster, the self-healing test, and the cleanup performed afterwards. Every value below was observed from real command output during the session, not copied from the lab template.

- **Student Name:** Binay Ghimire
- **Student ID:** C7576087
- **Cluster Type Used:** minikube (local single-node cluster, Docker driver, Kubernetes v1.37.0)
- **Container Image Built:** `ccd-k8s-app:v1` — built with `docker build -t ccd-k8s-app:v1 .`, verified locally with `docker run` (`/health` returned `{"status":"ok", ...}`), then loaded into the cluster with `minikube image load ccd-k8s-app:v1` because the cluster uses the containerd runtime
- **Pods Running (`kubectl get pods`):** 3/3 Running after `kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml` and `kubectl rollout status deployment/ccd-cloud-deployment`:

  ```text
  NAME                                    READY   STATUS    RESTARTS   AGE
  ccd-cloud-deployment-5975cfbd55-cq4n2   1/1     Running   0          6m
  ccd-cloud-deployment-5975cfbd55-gmlqk   1/1     Running   0          7s
  ccd-cloud-deployment-5975cfbd55-xspkv   1/1     Running   0          6m
  ```

  The Deployment itself reported `3/3` ready, `3` up-to-date and `3` available, and the Service `ccd-cloud-service` (LoadBalancer, Cluster IP `10.102.112.171`, port `80` → `targetPort 8000`) selected all pods labelled `app: ccd-cloud-app`.

- **Self-Healing Verified (`kubectl delete pod`):** Yes. Deleted pod `ccd-cloud-deployment-5975cfbd55-6bq9j`; the Deployment controller immediately created a replacement pod, `ccd-cloud-deployment-5975cfbd55-gmlqk`, which reached `1/1 Running` within seconds and returned `{"status":"ok","pod":"ccd-cloud-deployment-5975cfbd55-gmlqk"}` from its `/health` endpoint. The workload returned to 3/3 replicas with no manual intervention.
- **Cleanup Confirmed (`minikube stop` / `eksctl delete cluster`):** Yes — the `ccd-cloud-deployment` Deployment and `ccd-cloud-service` Service were deleted from the cluster and `minikube stop` was run afterwards (verified with `minikube status`). No AWS EKS cluster was created for this lab, so no cloud charges were incurred.

## Reflection & Observations

### 1. Docker container (`docker run`) versus a Kubernetes Deployment with `replicas: 3`

With plain Docker, `docker run` starts exactly one container with one container ID and hostname (locally, `c21b50e5d7e5`). If that process dies or the container is removed, nothing replaces it, and scaling to three copies means manually starting and wiring up three containers yourself.

A Kubernetes `Deployment` instead declares a *desired state* — here, 3 replicas of the `ccd-k8s-app:v1` image, each with resource requests/limits (`cpu: "100m"`/`memory: "128Mi"` requested, `cpu: "250m"`/`memory: "256Mi"` maximum). The Deployment controller continuously compares the actual pods against that desired state: it starts missing pods, replaces deleted ones, and terminates extras. All pods share the label `app: ccd-cloud-app`, so the Service can find them automatically and distribute traffic across whichever replicas are currently Ready. That declarative reconciliation is what provides self-healing and load balancing, neither of which a single `docker run` command gives you.

### 2. Why `livenessProbe` and `readinessProbe` target `/health` on port `8000`

The FastAPI application listens on port `8000` inside the container (the `containerPort` in the manifest), and its `/health` endpoint is deliberately lightweight: it returns `{"status": "ok", "pod": <hostname>}` without touching any database or external service, so a probe response means "the HTTP server process is up and responding".

The two probes use that endpoint differently:

- The **readinessProbe** decides whether a pod should receive traffic. Until the first `/health` checks succeed, the pod is kept out of the Service endpoints; if checks start failing, the pod is removed from rotation until it is healthy again.
- The **livenessProbe** decides whether a pod should be restarted. If `/health` keeps failing, kubelet restarts the container in that pod, because the process is assumed stuck or broken rather than merely "not ready yet".

Using the dedicated `/health` route instead of `/` keeps probes fast and independent of page rendering, and probing over HTTP on port `8000` matches how the real Service traffic reaches the application.

### 3. What happened to the pod hostname on `/` when refreshing and deleting pods

The home page at `/` displays the serving pod's hostname, which in Kubernetes is the pod name. Refreshing the page through the Service (`minikube service ccd-cloud-service`, which exposes the LoadBalancer/NodePort) returned different hostnames on successive requests — for example `...-6bq9j`, `...-cq4n2`, and `...-xspkv` — proving that kube-proxy was load-balancing requests across all three replicas.

After pod `...-6bq9j` was deleted, its hostname disappeared from the rotation and the replacement pod `...-gmlqk` appeared instead, initially with a new pod IP. One nuance observed during testing: `kubectl port-forward svc/ccd-cloud-service` stuck to a single pod (`...-6bq9j`) for every request, because port-forwarding connects to one chosen endpoint — unlike the Service URL, which balanced across pods.

### 4. Local minikube versus managed AWS EKS (CaaS) — cost and operations

**minikube** runs a real Kubernetes control plane inside a single local node on my own machine. It costs nothing, starts quickly, and is ideal for learning and development, but it has no high availability (one node is also the control plane), limited CPU/memory from my laptop, no cloud load balancer (minikube simulates one), and I am responsible for the node itself.

**AWS EKS** is Containers-as-a-Service (CaaS): AWS manages the Kubernetes control plane (API server, etcd, scheduling across Availability Zones) while I manage worker node groups and workloads. That buys multi-AZ resilience, scaling to many nodes, IAM integration, and real LoadBalancers, but it is not free — the EKS control plane alone costs roughly $0.10/hour plus the EC2 worker nodes and load balancers, and it is not covered by the AWS Free Tier for this lab. For a short classroom exercise, minikube gives the same Kubernetes concepts (Deployments, Services, probes, self-healing) at zero cost; EKS is the choice when the workload must run continuously in the cloud.

### 5. How cluster cleanup was verified so no charges remain

Cleanup happened in two layers. First, the workload was removed explicitly (`kubectl delete deployment ccd-cloud-deployment` and `kubectl delete service ccd-cloud-service`) and confirmed gone with `kubectl get pods -l app=ccd-cloud-app`, which returned no pods. Second, the local cluster itself was shut down with `minikube stop` and confirmed with `minikube status`. Because Option A (minikube) was used and no EKS cluster, node group, or LoadBalancer was ever created in AWS, there are no cloud resources to leak charges — if EKS had been used, the equivalent verification would be running `eksctl delete cluster --name ccd-k8s-cluster --region us-east-1` and checking the AWS console for leftover node groups and load balancers afterwards.
