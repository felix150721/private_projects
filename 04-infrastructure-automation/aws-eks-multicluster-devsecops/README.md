# aws-eks-ecommerce-devsecops

## Architecture

![Architecture: GitLab CI/CD to AWS EKS](docs/architecture.svg)

GitLab CI/CD jobs run on a self-hosted EC2 runner and get short-lived AWS credentials through GitLab OIDC and AWS STS, so no static AWS keys are stored. Each job assumes its own IAM role:

| Job | IAM role | Used for |
|---|---|---|
| `app_build` | `gitlab-ecommerce-ecr-push-dev` | Push images to Amazon ECR |
| `app_deploy` | `gitlab-ecommerce-eks-deploy-dev` | Deploy to EKS (`AmazonEKSEditPolicy` on the app namespaces) |
| `terraform_*` | `gitlab-ecommerce-terraform-dev` | Manage the VPC, EKS and ECR, with Terraform state in S3 |

To edit the diagram, open [docs/architecture.excalidraw](docs/architecture.excalidraw) at [excalidraw.com](https://excalidraw.com) or with the VS Code Excalidraw extension. Then export it again as `docs/architecture.svg`.

## Services

Four Flask microservices, each served by gunicorn on port `5000` and exposed inside the cluster by a `ClusterIP` Service on port `80`.

| Service | Namespace | Endpoints | Notes |
|---|---|---|---|
| product-service | `ecommerce-product` | `GET /health`, `GET /products`, `GET /products/<id>` | Static product catalogue |
| cart-service | `ecommerce-cart` | `GET /health`, `GET /cart/<user_id>`, `POST /cart/<user_id>/items`, `DELETE /cart/<user_id>/items/<product_id>`, `DELETE /cart/<user_id>` | Calls product-service to look up products |
| user-service | `ecommerce-user` | `GET /health`, `POST /users/register`, `POST /users/login`, `GET /users/me` | Signs login tokens with `USER_SERVICE_SECRET_KEY` (Kubernetes Secret `user-service-secret`) |
| order-service | `ecommerce-order` | `GET /health`, `POST /orders`, `GET /orders/<order_id>` | Calls cart-service through `CART_SERVICE_URL` |

Internal DNS names follow `<service>.<namespace>.svc.cluster.local`, for example `http://cart-service.ecommerce-cart.svc.cluster.local`.

## Repository layout

```
.gitlab-ci.yml              Pipeline entry point: stages, Terraform jobs, includes
.gitlab/ci/<svc>-service.yml   Test + build/push jobs for one service
.gitlab/ci/<svc>-deploy.yml    Deploy job for one service
apps/<svc>-service/         Flask app, Dockerfile, requirements.txt, tests/
k8s/<svc>-service/          namespace, serviceaccount, service, deployment manifests
terraform/bootstrap/        IAM: GitLab OIDC provider, CI roles, EKS service roles, S3 state bucket, deploy access entry
terraform/environments/dev/ VPC, ECR repositories and EKS cluster (uses terraform/modules)
terraform/modules/          vpc, ecr, eks (iam and rds are not used yet)
terraform/runner/           Self-hosted GitLab Runner on EC2
docs/                       Architecture diagram (.excalidraw source + .svg)
```

## CI/CD pipeline

Stages run in this order:

```
app_test -> app_build -> app_deploy -> validate -> oidc_test -> plan -> apply -> destroy_plan -> destroy_apply
```

| Job | Runs when | Image |
|---|---|---|
| `<svc>_service_test` | Automatically, when `apps/<svc>-service/**` or its CI file changes on `main` | `python:3.12-slim` |
| `<svc>_service_build_push` | Manual, after the tests pass | `moby/buildkit:rootless` |
| `<svc>_service_deploy` | Manual, on `main` (most deploy jobs only appear when the service's manifests or CI files change) | `alpine:3.23` + aws-cli + kubectl |
| `terraform_validate`, `aws_oidc_test`, `terraform_plan` | Every pipeline on `main` | `hashicorp/terraform:1.14.0` |
| `terraform_apply` | Manual, after a plan | `hashicorp/terraform:1.14.0` |
| `terraform_destroy_plan`, `terraform_destroy_apply` | Manual, only when the pipeline is started from the web UI with `cleanup = YES` | `hashicorp/terraform:1.14.0` |

All jobs run on the self-hosted runner tagged `ec2-terraform`. Images are tagged with the commit SHA (`$CI_COMMIT_SHA`), so build and deploy a service from the same pipeline.

### Required GitLab CI/CD variables

Set these under **Settings → CI/CD → Variables**:

| Variable | Value |
|---|---|
| `AWS_ROLE_ARN` | ARN of `gitlab-ecommerce-terraform-dev` |
| `AWS_ECR_ROLE_ARN` | ARN of `gitlab-ecommerce-ecr-push-dev` |
| `AWS_EKS_DEPLOY_ROLE_ARN` | ARN of `gitlab-ecommerce-eks-deploy-dev` |
| `TF_STATE_BUCKET` | `ecommerce-tfstate-122610519603-us-east-1` |
| `USER_SERVICE_SECRET_KEY` | At least 32 random characters (`openssl rand -hex 32`). Mark it Masked, Hidden and Protected |

The trust policies only accept tokens from the protected `main` branch, so these jobs fail on any other branch.

## First-time setup

1. **Bootstrap IAM and state (run locally with admin credentials).**
   ```bash
   cd terraform/bootstrap
   terraform init
   terraform apply
   ```
   This creates the GitLab OIDC provider, the CI roles and policies, the EKS cluster and node roles, and the S3 state bucket. State for this folder is kept locally.

2. **Create the runner.** Apply `terraform/runner`, then register the runner with the `ec2-terraform` tag. See [self-runner.md](self-runner.md). The runner's `config.toml` needs `security_opt = ["seccomp:unconfined", "apparmor:unconfined"]` under `[runners.docker]` for rootless BuildKit.

3. **Create the VPC, ECR and EKS.** Push to `main` and run the manual `terraform_apply` job.

4. **Give the deploy role access to the cluster.** The access entry lives in bootstrap and needs the cluster to exist first:
   ```bash
   cd terraform/bootstrap
   terraform apply \
     -target=aws_eks_access_entry.gitlab_eks_deploy \
     -target=aws_eks_access_policy_association.gitlab_eks_deploy
   ```

5. **Create the namespaces (cluster admin).**
   ```bash
   aws eks update-kubeconfig --name ecommerce-dev-eks --region us-east-1
   # Applies every k8s/<svc>/namespace.yaml, so new services are picked up automatically
   kubectl apply $(printf -- '-f %s ' k8s/*/namespace.yaml)
   ```

## Deploying a service

1. Commit a change under `apps/<svc>-service/` and push to `main`.
2. The test job runs automatically.
3. Run `<svc>_service_build_push` to build the image and push it to `ecommerce-dev/<svc>-service:<commit SHA>`.
4. Run `<svc>_service_deploy` to apply the manifests and wait for the rollout.

Check the result:

```bash
kubectl get deployments,pods,services -n ecommerce-<svc>
kubectl port-forward -n ecommerce-<svc> service/<svc>-service 8080:80
curl http://localhost:8080/health
```

## Running a service locally

```bash
cd apps/<svc>-service
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python -m unittest discover -s tests -v                    # run the tests
gunicorn --bind 0.0.0.0:5000 app.main:app                  # start the API
```

user-service needs a signing key before it starts:

```bash
export USER_SERVICE_SECRET_KEY="$(openssl rand -hex 32)"
```

## After the EKS cluster is rebuilt

Destroying and recreating the cluster removes everything stored inside it. Before deploying again:

- Re-apply the deploy role's access entry (step 4 of [First-time setup](#first-time-setup)). Without it, deploy jobs fail with `Unauthorized`.
- Re-create the namespaces (step 5).
- Rebuild or redeploy each service. user-service re-creates its Secret on every deploy.

## Tearing down

In GitLab, open **Build → Pipelines → Run pipeline** on `main` and set the input `cleanup = YES`, then run `terraform_destroy_plan` and `terraform_destroy_apply`. This removes the VPC, ECR repositories and EKS cluster. The bootstrap resources (IAM roles, OIDC provider, S3 bucket) and the runner stay, because they are managed separately.

## Known limitations

- **In-memory data.** Carts, users and orders are kept in Python dictionaries. They are lost when a pod restarts and are not shared between replicas.
- **No external access.** All Services are `ClusterIP`; there is no Ingress or load balancer yet. Use `kubectl port-forward` to reach them.
- **Single environment.** Only `dev` exists.

## More documentation

- [workflow.md](workflow.md): project workflow notes
- [self-runner.md](self-runner.md): setting up the self-hosted GitLab Runner
- [troubleshooting.md](troubleshooting.md): errors met so far and their fixes
- [useful_cmd.md](useful_cmd.md): handy kubectl and AWS commands
- [apps/product-service/readme.md](apps/product-service/readme.md) and [apps/cart-service/readme.md](apps/cart-service/readme.md): per-service details
