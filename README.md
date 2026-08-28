# devops-final-pipeline

Proyecto final del curso DevOps & Cloud de CoderHouse.

El objetivo fue armar un pipeline de CI/CD para una aplicación desarrollada en Python/Flask, automatizando los tests, análisis de seguridad, construcción de la imagen Docker y despliegue en Kubernetes.

También se trabajó con Terraform para IaC y se agregó monitoreo con Prometheus y Grafana.

## Tecnologías utilizadas

- Python / Flask
- Pytest
- Git y GitHub
- GitHub Actions
- Docker
- GitHub Container Registry
- Kubernetes
- Terraform
- CodeQL
- OWASP ZAP
- Helm
- Prometheus
- Grafana

## Estructura

```text
devops-final-pipeline/
|
|-- .github/workflows/
|   `-- ci-cd.yml
|
|-- app/
|-- kubernetes/
|-- terraform/
|-- Dockerfile
|-- .dockerignore
|-- .gitignore
`-- README.md
```

## Pipeline CI/CD

El pipeline se ejecuta automáticamente cuando se hace un push o pull request a `main`.

El flujo que quedó implementado es:

```text
Tests -------------+
CodeQL ------------+--> Docker Build & Push --> OWASP ZAP --> Deploy Kubernetes
Terraform Check ---+
```

Primero se ejecutan los tests, el análisis SAST con CodeQL y las validaciones de Terraform.

Si estas etapas terminan correctamente se construye la imagen Docker y se publica en GHCR.

Después se ejecuta el análisis DAST con OWASP ZAP y finalmente se realiza el deploy en Kubernetes.

Para el deploy se configuró un self-hosted runner en Windows, ya que el cluster utilizado para el proyecto es local.

## Docker

La aplicación está containerizada con Docker.

El pipeline genera la imagen y la publica en GitHub Container Registry utilizando los tags:

```text
latest
<commit-sha>
```

Para probarla localmente:

```bash
docker build -t devops-final-app .
docker run -p 5000:5000 devops-final-app
```

La aplicación queda disponible en el puerto `5000`.

## Tests

Los tests se realizan con Pytest y se ejecutan automáticamente desde GitHub Actions:

```bash
pytest -v
```

También se utiliza el endpoint `/health` para validar que la aplicación esté funcionando correctamente.

## Terraform

Los archivos de Terraform se encuentran dentro de la carpeta `terraform`.

En el pipeline se realizan las siguientes validaciones:

```bash
terraform init -backend=false
terraform fmt -check
terraform validate
```

Esto permite validar la configuración de Terraform antes de continuar con el build.

## Seguridad

Para la parte de seguridad agregué dos tipos de análisis al pipeline.

**SAST:** se utiliza CodeQL para analizar el código Python.

**DAST:** se utiliza OWASP ZAP Baseline Scan sobre la aplicación en ejecución.

El análisis de ZAP se ejecuta después del Docker Build y antes del deploy en Kubernetes.

## Kubernetes

Los manifiestos se encuentran en la carpeta `kubernetes`:

- `deployment.yaml`
- `service.yaml`
- `ingress.yaml`
- `hpa.yaml`

La aplicación trabaja inicialmente con 2 réplicas.

En el Deployment también se configuraron requests y limits de CPU y memoria, además de readiness y liveness probes utilizando `/health`.

Después de generar una nueva imagen, el pipeline actualiza automáticamente el Deployment con la imagen correspondiente al commit.

## HPA y uso de recursos

Se configuró un Horizontal Pod Autoscaler con:

```text
Mínimo: 2 réplicas
Máximo: 5 réplicas
CPU objetivo: 50%
```

También se definieron estos recursos para los containers:

```text
Requests:
CPU: 100m
Memory: 128Mi

Limits:
CPU: 500m
Memory: 256Mi
```

Con esto busqué evitar asignar recursos de más y permitir que la aplicación pueda escalar según la demanda.

## Monitoreo

Para el monitoreo instalé `kube-prometheus-stack` mediante Helm.

El stack quedó desplegado en el namespace `monitoring` e incluye principalmente:

- Prometheus
- Grafana
- Alertmanager
- kube-state-metrics
- Node Exporter

Para revisar los componentes:

```bash
kubectl get pods -n monitoring
kubectl get svc -n monitoring
```

Grafana se puede acceder localmente haciendo un port-forward:

```bash
kubectl port-forward -n monitoring service/monitoring-grafana 3000:80
```

Luego se accede desde el navegador por `localhost:3000`.

Se utilizaron los dashboards incluidos en el stack para visualizar información del cluster Kubernetes.

## Validaciones

Algunos comandos utilizados para validar el despliegue fueron:

```bash
kubectl get pods
kubectl get deployment devops-final-app
kubectl get services
kubectl get ingress
kubectl get hpa
```

Para validar el monitoreo:

```bash
kubectl get pods -n monitoring
kubectl get svc -n monitoring
```

## Resultado

El pipeline final quedó compuesto por:

```text
Push a main
     |
     +--> Tests
     +--> CodeQL
     +--> Terraform Check
              |
              v
       Docker Build & Push
              |
              v
         OWASP ZAP
              |
              v
       Deploy Kubernetes
```

De esta forma quedaron integrados en el mismo proyecto el pipeline CI/CD, Docker, Terraform, Kubernetes, análisis de seguridad y monitoreo.