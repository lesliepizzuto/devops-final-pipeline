\# devops-final-pipeline



Proyecto final del curso DevOps \& Cloud de CoderHouse.



El objetivo del proyecto es implementar un pipeline de CI/CD para automatizar las pruebas, construcción de la imagen Docker y despliegue de una aplicación Python en Kubernetes.



\## Tecnologías utilizadas



\- Python / Flask

\- Git y GitHub

\- GitHub Actions

\- Docker

\- GitHub Container Registry (GHCR)

\- Kubernetes

\- Terraform

\- CodeQL



\## Estructura



```text

devops-final-pipeline/

├── .github/workflows/

│   └── ci-cd.yml

├── app/

├── kubernetes/

├── terraform/

├── Dockerfile

├── .dockerignore

├── .gitignore

└── README.md

```



\## Pipeline



El pipeline se ejecuta automáticamente cuando se realiza un push a la rama `main`.



El flujo actual es:



```text

Tests ───────────┐

CodeQL ──────────┼──> Docker Build \& Push ──> Deploy Kubernetes

Terraform Check ─┘

```



Primero se ejecutan los tests de la aplicación con Pytest, el análisis de seguridad con CodeQL y las validaciones de Terraform.



Si estas etapas finalizan correctamente, se construye la imagen Docker y se publica en GitHub Container Registry.



Finalmente se realiza el deploy en Kubernetes utilizando un self-hosted runner configurado en Windows.



\## Docker



La imagen de la aplicación se genera automáticamente desde el pipeline y se publica en GHCR con dos tags:



```text

latest

<commit-sha>

```



Para probar la imagen localmente también se puede ejecutar:



```bash

docker build -t devops-final-app .

docker run -p 5000:5000 devops-final-app

```



\## Kubernetes



Para el despliegue se utilizaron los siguientes manifiestos:



\- `deployment.yaml`

\- `service.yaml`

\- `ingress.yaml`

\- `hpa.yaml`



El Deployment utiliza 2 réplicas y tiene configurados requests y limits de recursos, además de readiness y liveness probes sobre `/health`.



Luego de cada nueva imagen, el pipeline actualiza automáticamente el Deployment con la versión correspondiente al commit ejecutado.



\## Terraform



La configuración de Terraform se encuentra en la carpeta `terraform`.



Como parte del pipeline se ejecutan:



```bash

terraform init -backend=false

terraform fmt -check

terraform validate

```



De esta forma se valida la configuración antes de continuar con el build y el deploy.



\## Seguridad



Se agregó CodeQL al pipeline para realizar análisis estático del código antes de generar la imagen Docker.



\## CI/CD



El flujo final implementado es:



```text

Push a main

&#x20;   |

&#x20;   +--> Tests

&#x20;   +--> CodeQL

&#x20;   +--> Terraform Check

&#x20;             |

&#x20;             v

&#x20;      Docker Build \& Push

&#x20;             |

&#x20;             v

&#x20;      Deploy Kubernetes

```



El deploy se realiza solamente si las etapas anteriores terminan correctamente.

