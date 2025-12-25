# Kubernetes Deployment & Observability Project

This project demonstrates a complete end-to-end deployment of a scalable microservice on Kubernetes. It includes:
- **Python Flask Microservice**: A simple app with a load generation endpoint.
- **Dockerization**: Multi-stage Docker build.
- **Helm Charts**: For managing Kubernetes manifests (Deployment, Service, HPA).
- **Horizontal Pod Autoscaling (HPA)**: Automatically scales pods based on CPU usage.
- **Datadog Observability**: Integrated APM, Logs, and Metrics.

## Prerequisites

- **Kubernetes Cluster**: A running cluster (e.g., Minikube, EKS, GKE, AKS).
- **kubectl**: Installed and configured to talk to your cluster.
- **Helm**: Installed (v3+).
- **Docker**: Installed and running.
- **Datadog Account**: You need an API Key and App Key.
- **Container Registry**: Docker Hub or any other registry to push your image.

## Step-by-Step Implementation Guide

### 1. Build and Push the Docker Image

Navigate to the `app` directory and build the image. Replace `your-docker-username` with your actual Docker Hub username.

```bash
cd app
docker build -t your-docker-username/microservice-app:v1 .
```

Push the image to your registry:

```bash
docker push your-docker-username/microservice-app:v1
```

### 2. Update Helm Values

Open `helm/microservice-app/values.yaml` and update the `image.repository` to match your image:

```yaml
image:
  repository: your-docker-username/microservice-app
  tag: "v1"
```

### 3. Install Datadog Agent

If you haven't already, install the Datadog Agent on your cluster using Helm. Replace `<YOUR_API_KEY>` and `<YOUR_APP_KEY>` with your actual keys from Datadog.

```bash
helm repo add datadog https://helm.datadoghq.com
helm repo update

helm install datadog-agent datadog/datadog \
  --set datadog.apiKey=<YOUR_API_KEY> \
  --set datadog.appKey=<YOUR_APP_KEY> \
  --set datadog.site=datadoghq.com \
  --set datadog.logs.enabled=true \
  --set datadog.logs.containerCollectAll=true \
  --set datadog.apm.portEnabled=true \
  --set clusterAgent.enabled=true \
  --set clusterAgent.metricsProvider.enabled=true
```

> **Note**: Ensure `clusterAgent.metricsProvider.enabled=true` is set if you want to use Datadog metrics for HPA (optional, this project uses standard CPU metrics by default).

### 4. Deploy the Application

Deploy the microservice using your local Helm chart:

```bash
cd .. # Go back to the root of the project
helm install microservice-app ./helm/microservice-app
```

Verify the deployment:

```bash
kubectl get pods
kubectl get svc
```

### 5. Verify Horizontal Pod Autoscaling (HPA)

The HPA is configured to scale up when CPU usage exceeds 50%.

1. **Check HPA status**:
   ```bash
   kubectl get hpa -w
   ```

2. **Generate Load**:
   Run a temporary pod to send traffic to the load endpoint.
   ```bash
   kubectl run -i --tty load-generator --image=busybox /bin/sh
   ```
   Inside the pod, run a loop to hit the `/load` endpoint (replace `<SERVICE_IP>` with the ClusterIP of your service):
   ```sh
   while true; do wget -q -O- http://microservice-app/load; done
   ```

3. **Observe Scaling**:
   Watch the `kubectl get hpa -w` output. You should see the `TARGETS` percentage rise and the `REPLICAS` count increase.

### 6. Verify Observability in Datadog

1. **APM**: Go to **APM > Services** in Datadog. You should see `microservice-app`. Click on it to see traces, latency, and throughput.
2. **Logs**: Go to **Logs**. You should see logs from your application containers.
3. **Metrics**: Go to **Metrics > Explorer**. Search for `kubernetes.cpu.usage` filtered by `kube_deployment:microservice-app`.

## Cleanup

To remove the application:

```bash
helm uninstall microservice-app
```

To remove the Datadog agent:

```bash
helm uninstall datadog-agent
```
