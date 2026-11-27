# Despliegue en Kubernetes

Los manifiestos despliegan PostgreSQL persistente y dos réplicas del backend, con sondas de inicio, disponibilidad y vida, recursos, PDB, escalado horizontal e Ingress.

## 1. Construir y publicar la imagen

```sh
docker build -t focusmood-backend:local backend
```

Para un clúster remoto, publica la imagen en tu registro y cambia `image` en `backend.yaml` o usa:

```sh
kubectl kustomize infrastructure/kubernetes | sed 's|focusmood-backend:local|REGISTRO/focusmood-backend:VERSION|' | kubectl apply -f -
```

## 2. Crear secretos

No apliques `secret.example.yaml` con sus valores de ejemplo. Crea el secreto desde variables seguras:

```sh
kubectl apply -f infrastructure/kubernetes/namespace.yaml
kubectl -n focusmood create secret generic focusmood-secrets \
  --from-literal=DB_PASSWORD='cambia-esta-clave' \
  --from-literal=JWT_SECRET='secreto-aleatorio-de-al-menos-32-caracteres' \
  --from-literal=GEMINI_API_KEY='tu-clave-real-de-gemini'
```

En PowerShell usa acentos graves para dividir el comando o ejecútalo en una sola línea.

## 3. Aplicar

```sh
kubectl apply -k infrastructure/kubernetes
kubectl -n focusmood rollout status statefulset/focusmood-postgres
kubectl -n focusmood rollout status deployment/focusmood-backend
kubectl -n focusmood get pods,svc,ingress,hpa,pdb,pvc
```

El HPA requiere Metrics Server. El Ingress requiere un controlador NGINX y que `focusmood.local` resuelva hacia la IP del Ingress.

Para una prueba sin Ingress:

```sh
kubectl -n focusmood port-forward service/focusmood-backend 8080:8080
```

- Salud: `http://localhost:8080/actuator/health`
- OpenAPI: `http://localhost:8080/v3/api-docs`
- Swagger UI: `http://localhost:8080/swagger-ui.html`

## Eliminación

```sh
kubectl delete -k infrastructure/kubernetes
```

El PVC puede permanecer según la política del clúster. Elimínalo manualmente solo si deseas borrar definitivamente los datos.
