# Implementing Istio on EKS

Before setting up Istio, check version compatibility:
<https://istio.io/latest/docs/releases/supported-releases/>

We are installing **Istio 1.32.0** on **EKS 1.36.6**.

## 1. Prechecks

```bash
kubectl get nodes
kubectl get namespaces
kubectl get pods -n istio-system
```

## 2. IAM role for GitLab

Installing Istio from GitLab needs permission for cluster-scoped resources: CRDs, gateways and mesh-wide configuration. The normal app deploy role is namespace-scoped, so Istio uses its own role. Skip this if the role already exists.

### Create the role

AWS Console → IAM → Roles → Create role

| Field | Value |
|---|---|
| Trusted entity type | Web identity |
| Identity provider | gitlab.com |
| Audience | sts.amazonaws.com |
| Group | zinmoe-tech |
| Role name | gitlab-ecommerce-istio-admin-dev |

### Trust relationship

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::122610519603:oidc-provider/gitlab.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "gitlab.com:aud": "sts.amazonaws.com",
          "gitlab.com:sub": "project_path:zinmoe-tech/aws-eks-ecommerce-devsecops:ref_type:branch:ref:main"
        }
      }
    }
  ]
}
```

### Permissions policy

Policy name: `ecommerce-istio-eks-access-dev`

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DescribeEKSCluster",
      "Effect": "Allow",
      "Action": "eks:DescribeCluster",
      "Resource": "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks"
    }
  ]
}
```

### GitLab CI/CD variable

| Variable | Value |
|---|---|
| `AWS_ISTIO_ADMIN_ROLE_ARN` | `arn:aws:iam::122610519603:role/gitlab-ecommerce-istio-admin-dev` |

## 3. Istio Helm installation with GitLab CI/CD

```
aws-eks-ecommerce-devsecops/
├── istio/
│   ├── control-plane/
│   │   └── values.yaml
│   ├── ingress/
│   │   └── values.yaml
│   ├── egress/
│   │   └── values.yaml
│   └── observability/
│       ├── prometheus.yaml
│       └── grafana.yaml
├── .gitlab/
│   └── ci/
│       └── istio.yml
└── .gitlab-ci.yml
```

Run the manual jobs in this order:

1. `istio_base_install`: CRDs
2. `istiod_install`: control plane
3. `istio_ingress_install`: ingress gateway
4. `istio_egress_install`: egress gateway

## 4. Add services to the mesh

### Before you start

```bash
kubectl get pods -n istio-system
kubectl get pods -n istio-ingress
kubectl get pods -n istio-egress

kubectl get deployments -n ecommerce-frontend
kubectl get deployments -n ecommerce-product

kubectl get peerauthentication -A
kubectl get namespace ecommerce-frontend ecommerce-product --show-labels
```

### Phase 1: Frontend and product

Run the `istio_mesh_frontend_product` job. It:

1. Checks that `istiod` is running.
2. Checks that the `frontend` and `product-service` deployments exist.
3. Prints existing `PeerAuthentication` policies and namespace labels.
4. Adds `istio-injection=enabled` to both namespaces.
5. Restarts product first, then frontend, so the new pods get a sidecar.
6. Lists the pods. `READY` should be `2/2`.

### Phase 2: Cart, order, payment and user

Run the `istio_mesh_backend_services` job after Phase 1. It does the same steps for the other four namespaces. It restarts them in dependency order (cart → product, order → cart, payment → order), so each service's dependencies are already in the mesh.

## 5. Verify the sidecar and mTLS

### Check that pods have a sidecar

```bash
kubectl get pods -n ecommerce-product
```

```
NAME                               READY   STATUS    RESTARTS   AGE
product-service-7b48497ff6-gds7v   2/2     Running   0          11m
product-service-7b48497ff6-ms9fn   2/2     Running   0          11m
```

`2/2` means the app container plus `istio-proxy`.

### Check mTLS with Envoy metrics

1. Port-forward the frontend:

   ```bash
   kubectl port-forward service/frontend -n ecommerce-frontend 8085:80
   ```

2. Send 10 requests:

   ```bash
   for i in $(seq 1 10); do curl -fsS http://127.0.0.1:8085/api/products > /dev/null; done
   ```

3. In a new terminal, port-forward product's Envoy metrics port (15090):

   ```bash
   kubectl port-forward -n ecommerce-product deploy/product-service 19090:15090
   ```

4. In another terminal, look for requests from frontend that arrived over mTLS:

   ```bash
   curl -fsS http://127.0.0.1:19090/stats/prometheus \
     | grep '^istio_requests_total{' \
     | grep 'reporter="destination"' \
     | grep 'source_workload_namespace="ecommerce-frontend"' \
     | grep 'connection_security_policy="mutual_tls"'
   ```

   If this prints a line, frontend → product traffic is using mTLS. If it prints nothing, look for `connection_security_policy="none"`, which means the traffic is plain text.

## 6. Troubleshooting sidecar injection

### Namespace injection labels

```bash
kubectl get namespaces \
  ecommerce-frontend ecommerce-product \
  ecommerce-cart ecommerce-order \
  ecommerce-payment ecommerce-user \
  -L istio-injection \
  -L istio.io/rev
```

### Injection webhook

```bash
kubectl get mutatingwebhookconfigurations | grep -i istio
kubectl describe mutatingwebhookconfiguration istio-sidecar-injector
kubectl get mutatingwebhookconfiguration istio-sidecar-injector -o yaml
```

Summary of each webhook entry:

```bash
kubectl get mutatingwebhookconfiguration istio-sidecar-injector \
  -o json | jq '{
    webhooks: [
      .webhooks[] | {
        name,
        failurePolicy,
        namespaceSelector,
        objectSelector,
        rules,
        service: .clientConfig.service
      }
    ]
  }'
```

ဒီ command က Kubernetes API Server မှာ Istio Sidecar Injection Webhook register ဖြစ်နေလား စစ်ပေးပါတယ်။

Istio မှာ အဲဒီ webhook က Pod အသစ် ဖန်တီးတဲ့အချိန် Envoy Sidecar ကို inject လုပ်ပေးတာပါ။
ဆိုတာ MutatingWebhookConfiguration တစ်ခုထဲမှာ Webhook entries လေးခုရှိတယ် လို့ ဆိုလိုပါတယ်။ Envoy Pods လေးခုရှိတယ်လို့ မဆိုလိုပါဘူး။

### Test injection without creating a pod

`--dry-run=server` sends the pod through the webhook but doesn't create it. If injection works, the output includes `istio-proxy`.

```bash
kubectl run istio-injection-test \
  -n ecommerce-cart \
  --image=busybox:1.36 \
  --restart=Never \
  --dry-run=server \
  -o json | jq -r '.spec.containers[].name'
```

## 7. The sidecar injector ConfigMap

```console
$ kubectl get configmap istio-sidecar-injector -n istio-system
NAME                     DATA   AGE
istio-sidecar-injector   2      89m
```

`DATA 2` means it has two keys, `config` and `values`:

```console
$ kubectl get configmap istio-sidecar-injector -n istio-system -o json | jq '.data | keys'
[
  "config",
  "values"
]
```

| Key | What it is |
|---|---|
| `config` | The rules (which pods get a sidecar) and the templates (what gets added to the pod). |
| `values` | The settings the templates use, such as the proxy image and resources. They come from the `istiod` Helm values. |

Don't edit this ConfigMap by hand. Helm manages it, so change the istiod Helm values and re-run `istiod_install`.

### Explore `values`

1. Save the values to a file. Don't commit it, because it's a cluster snapshot.

   ```bash
   kubectl get configmap istio-sidecar-injector -n istio-system \
     -o jsonpath='{.data.values}' | jq . > injector-values.json
   ```

2. List the top-level sections:

   ```console
   $ jq 'keys' injector-values.json
   [
     "gateways",
     "global",
     "pilot",
     "revision",
     "sidecarInjectorWebhook"
   ]
   ```

   | Section | What's inside |
   |---|---|
   | `gateways` | Settings for the ingress and egress gateways. |
   | `global` | Settings shared by everything: image registry, version, proxy settings. |
   | `pilot` | Settings for istiod. |
   | `revision` | The Istio revision name. It's empty if you didn't set one. |
   | `sidecarInjectorWebhook` | Settings for the injection step itself. |

3. Look at useful values:

   ```bash
   jq '.global.proxy.resources' injector-values.json   # sidecar CPU/memory
   jq '.global.proxy.logLevel' injector-values.json    # proxy log level
   ```

4. Search for any setting by name:

   ```bash
   jq -r 'paths | map(tostring) | join(".")' injector-values.json | grep -i memory
   ```

## 8. Observability: Prometheus and Grafana

Run the `istio_observability_install` job. It installs `istio/observability/prometheus.yaml` and `grafana.yaml` into `istio-system`. If a `prometheus` or `grafana` Service already exists there, it stops instead of overwriting it.

### Open Grafana

```bash
kubectl port-forward -n istio-system svc/grafana 3000:3000
```

Then open <http://localhost:3000>, or run `istioctl dashboard grafana` if you have `istioctl` installed.

This demo install isn't hardened. **Don't expose Grafana publicly through a LoadBalancer or Ingress.**

### Dashboards to use

- **Istio Mesh Dashboard**: traffic rate, error rate and an overview of all services.
- **Istio Workload Dashboard**: pick one workload, for example `order-service`, to see who calls it, what it calls, and how its traffic behaves.

### Find plain-text traffic in Grafana

How to run a query in Grafana:

1. Click **Explore** in the left menu and choose the `Prometheus` data source.
2. On the query row, at the far right, click **Code** instead of **Builder**. The Metric and Label filters boxes turn into one text box.
3. Paste one of the queries below into the text box.
4. At the top right, click the **clock icon** and choose **Last 15 minutes**.
5. Press **Shift + Enter**, or click the blue **refresh button** at the top right.
6. To see the result as a table, open **Options** under the query, set **Format** to `Table` and **Type** to `Instant`, then run it again.

Example result:

| source_workload | destination_workload | connection_security_policy | Value |
|---|---|---|---|
| frontend | product-service | mutual_tls | 10 |

`mutual_tls` in every row means all of the traffic is encrypted with mTLS.

**Query A: traffic grouped by mTLS status (last 15 minutes)**

```promql
sum by (source_workload, destination_workload, connection_security_policy) (
  increase(
    istio_requests_total{
      reporter="destination",
      destination_workload_namespace=~"ecommerce-.*"
    }[15m]
  )
)
```

**Query B: traffic not confirmed as mTLS**

```promql
sum by (source_workload_namespace, source_workload, destination_workload_namespace, destination_workload) (
  increase(
    istio_requests_total{
      reporter="destination",
      destination_workload_namespace=~"ecommerce-.*",
      connection_security_policy!="mutual_tls"
    }[15m]
  )
)
```

Any row from Query B is traffic that wasn't reported as mTLS, usually plain-text requests. `source_workload="unknown"` often means a caller outside the mesh, but confirm it before assuming. You can show the query as a **Table** and save it as a panel called `Istio - Potential Plaintext Traffic`.

### If Grafana shows "No data"

Prometheus only records requests that actually happened, so send some traffic first:

```bash
# Terminal 1
kubectl port-forward service/frontend -n ecommerce-frontend 8085:80

# Terminal 2
for i in $(seq 1 20); do curl -fsS http://127.0.0.1:8085/api/products > /dev/null; done
```

Wait about 30 seconds, then press **Shift + Enter** again in Grafana.

If you still get nothing, run just `istio_requests_total` as the query:

- **That returns data:** the metric exists. Your services just haven't had traffic in the last 15 minutes.
- **That's empty too:** Prometheus isn't collecting from your pods. Check its targets as shown below and look for `kubernetes-pods` targets marked **DOWN**.

**Empty results don't prove everything is secure.** They only mean something when Prometheus is scraping every pod, real traffic has been sent, and the time window is long enough. To check that Prometheus is scraping:

```bash
kubectl port-forward -n istio-system svc/prometheus 9090:9090
```

Then open <http://localhost:9090/targets>.

## 9. When to enable STRICT mTLS

By default Istio is in PERMISSIVE mode: it uses mTLS between sidecars but still accepts plain text. Apply `STRICT` one namespace at a time, and only when:

1. Every service's sidecar is ready (`2/2`).
2. Prometheus collects metrics from every pod.
3. Real checkout traffic shows no unexpected plain-text connections (Query B is empty).
4. After switching to `STRICT`, the app still works and plain-text requests are refused.

Workflow: **PERMISSIVE → Monitor → Migrate → STRICT**.
