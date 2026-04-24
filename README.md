# TP7 ECS - AWS Fargate

Application Node.js conteneurisée déployée sur **AWS ECS Fargate** avec **ALB** et **Auto Scaling**.

## Objectifs du TP

- [x] Cluster ECS
- [x] Task Definition
- [x] Service ECS avec Load Balancer
- [x] Auto Scaling

## Architecture

```
User -> ALB -> ECS Service (Fargate) -> Container (Node.js)
```

## Fichiers du TP

| Fichier | Description |
|---------|-------------|
| `server.js` | Application Node.js (port 3000 + /health) |
| `Dockerfile` | Image Docker simple |
| `task-definition.json` | Définition de la tâche ECS |
| `deploy.ps1` | Script PowerShell de déploiement complet |

## Déploiement

### 1. Build & Push de l'image

```powershell
cd C:\Users\BK\Documents\tp7-ecs
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 312587932570.dkr.ecr.us-east-1.amazonaws.com

docker build -t tp7-app .
docker tag tp7-app:latest 312587932570.dkr.ecr.us-east-1.amazonaws.com/tp7-app:latest
docker push 312587932570.dkr.ecr.us-east-1.amazonaws.com/tp7-app:latest
```

### 2. Lancer le déploiement AWS

```powershell
.\deploy.ps1
```

Ce script crée automatiquement :
- Le **Cluster ECS**
- La **Task Definition**
- Le **Load Balancer** (ALB) + Target Group
- Le **Service ECS** (2 tâches par défaut)
- L'**Auto Scaling** (1 à 4 tâches, cible CPU 70%)

### 3. Vérifier le déploiement

```powershell
aws ecs describe-services --cluster tp7 --services tp7-service --region us-east-1
```

Accéder à l'application via l'ALB :
```powershell
aws elbv2 describe-load-balancers --names tp7-alb --query 'LoadBalancers[0].DNSName' --output text --region us-east-1
```

## Commandes utiles

```powershell
# Forcer un nouveau déploiement
aws ecs update-service --cluster tp7 --service tp7-service --force-new-deployment --region us-east-1

# Voir les logs
aws logs tail /ecs/tp7-app --follow --region us-east-1

# Supprimer le service
aws ecs delete-service --cluster tp7 --service tp7-service --force --region us-east-1
```

## Endpoints

- `GET /` - Page d'accueil
- `GET /health` - Health check pour le ALB

## Auteur

Projet réalisé dans le cadre du TP7 - DevOps AWS ECS Fargate.
