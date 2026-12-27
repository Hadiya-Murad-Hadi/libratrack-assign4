# LibraTrack on K3s
Library management system (Node.js, Express, MySQL) running on a two-node K3s cluster,
monitored with Prometheus, Alertmanager and Grafana, and deployed by Jenkins on every push.

- `RESPONSE_DELAY`: seconds the home page waits before responding (normally `0`)
- `k8s/`: Deployments, NodePort Services, database volume claim and HPA
- `monitoring/`: Prometheus, alert rules, Alertmanager, Grafana dashboard and the Docker commands
- `Jenkinsfile`: build, push to Docker Hub, roll out on K3s

The database password and JWT secret live only in a Kubernetes Secret, created on the master with:

    kubectl create secret generic libratrack-secret --from-literal=db-password=... --from-literal=jwt-secret=...
