import argparse
from pathlib import Path
import sys
import yaml

ROOT = Path(__file__).resolve().parent.parent


def check_step1() -> list[str]:
    errors = []
    dockerfile = ROOT / "Dockerfile"
    if not dockerfile.is_file():
        return ["Missing Dockerfile"]
    text = dockerfile.read_text(encoding="utf-8")
    for token in ("FROM python:3.12", "WORKDIR /app", "requirements.txt", "main.py", "EXPOSE 8000", "uvicorn"):
        if token not in text:
            errors.append(f"Dockerfile is missing '{token}'")
    return errors


def check_step2() -> list[str]:
    errors = check_step1()
    dep_path = ROOT / "k8s" / "deployment.yaml"
    svc_path = ROOT / "k8s" / "service.yaml"
    if not dep_path.is_file() or not svc_path.is_file():
        return errors + ["Missing k8s/deployment.yaml or k8s/service.yaml"]

    dep = yaml.safe_load(dep_path.read_text(encoding="utf-8"))
    svc = yaml.safe_load(svc_path.read_text(encoding="utf-8"))

    if dep.get("kind") != "Deployment":
        errors.append("deployment.yaml kind must be Deployment")
    spec = dep.get("spec", {})
    if spec.get("replicas", 0) < 3:
        errors.append("deployment.yaml spec.replicas must be at least 3")

    containers = spec.get("template", {}).get("spec", {}).get("containers", [])
    if not containers:
        errors.append("deployment.yaml must define at least one container")
    else:
        c = containers[0]
        if c.get("image") == "nginx:alpine":
            errors.append("Update container image in deployment.yaml to your built app image")
        if "livenessProbe" not in c or "readinessProbe" not in c:
            errors.append("deployment.yaml container must define both livenessProbe and readinessProbe on /health")
        res = c.get("resources", {})
        if "requests" not in res or "limits" not in res:
            errors.append("deployment.yaml container must define resources.requests and resources.limits")

    svc_spec = svc.get("spec", {})
    if svc_spec.get("selector", {}).get("app") != "ccd-cloud-app":
        errors.append("service.yaml spec.selector.app must be 'ccd-cloud-app'")
    ports = svc_spec.get("ports", [])
    if not ports or ports[0].get("targetPort") != 8000:
        errors.append("service.yaml must forward port 80 to targetPort: 8000")

    return errors


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--step", type=int, choices=[1, 2], required=True)
    args = parser.parse_args()

    errors = check_step1() if args.step == 1 else check_step2()
    if errors:
        for err in errors:
            print(f"❌ {err}")
        sys.exit(1)
    print(f"✅ Kubernetes Lab Step {args.step} validation passed!")


if __name__ == "__main__":
    main()
