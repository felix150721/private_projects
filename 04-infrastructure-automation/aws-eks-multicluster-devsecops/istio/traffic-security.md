How to manage traffic security between workload
##################################################

- We should check the current mTLS policy. Default mTLS policy is PERMISSIVE.
$kubectl get peerauthentication -A

- We can check active traffic in Grafana dashboard with Prometheus metric.

Example: 
sum by (
  connection_security_policy,
  source_workload,
  source_workload_namespace,
  destination_workload,
  destination_workload_namespace
) (
  rate(
    istio_requests_total{
      reporter="destination",
      connection_security_policy="mutual_tls"
    }[5m]
  )
)

- Sidecar status on namespaces
kubectl --context=microservices-eks get namespaces \
    -L istio-injection

kubectl get namespaces -L istio-injection

- We have enabled envoy proxy on every namespace. So, mTLS mode is PERMISSIVE by default.
Therefore, we will create new namespace and deployment that will be out of mesh.

Create namespace.
kubectl create namespace mtls-test

Disabeld sidecar.
kubectl label namespace mtls-test \
  istio-injection=disabled

cat <<'EOF' > curl-plaintext.yaml
apiVersion: v1
kind: Pod
metadata:
  name: curl-plaintext
  namespace: mtls-test
  labels:
    app: curl-plaintext
  annotations:
    sidecar.istio.io/inject: "false"
spec:
  containers:
  - name: curl
    image: curlimages/curl:8.12.1
    command: ["sleep", "36000"]
EOF

kubectl apply -f curl-plaintext.yaml

kubectl get pod curl-plaintext -n mtls-test \
  -o jsonpath='{.spec.containers[*].name}{"\n"}'

- Access to test container and send test traffic
kubectl exec -n mtls-test curl-plaintext -- \
  curl -v --max-time 5 \
  http://product-service.ecommerce-product.svc.cluster.local:80/

- After sending testing traffic, we can check Grafana dashboard.
sum by (
  connection_security_policy,
  source_workload,
  source_workload_namespace,
  destination_workload,
  destination_workload_namespace
) (
  rate(
    istio_requests_total{
      reporter="destination",
      destination_workload="product-service",
      connection_security_policy="none"
    }[5m]
  )
)

In Grafana, source_workload="unknown" and source_workload_namespace="unknown" show up because the client sending the request has no Istio sidecar proxy. Without one, the destination Envoy proxy has no way to know who sent the request.

We can verify it with pod ip address.
$ kubectl get pod curl-plaintext -n mtls-test -o wide
NAME             READY   STATUS    RESTARTS   AGE   IP           NODE                         NOMINATED NODE   READINESS GATES
curl-plaintext   1/1     Running   0          15m   10.0.12.46   ip-10-0-12-26.ec2.internal   <none>           <none>

$ kubectl logs -n ecommerce-product   deploy/product-service -c istio-proxy | grep 10.0.12.46
Found 2 pods, using pod/product-service-66b9797b8-4vd2j
[2026-11-25T08:23:05.504Z] "GET / HTTP/1.1" 404 - via_upstream - "-" 0 207 1 1 "-" "curl/8.12.1" "d8959b52-e548-4856-9ed0-79b34e7724d6" "product-service.ecommerce-product.svc.cluster.local" "10.0.11.53:5000" inbound|5000|| 127.0.0.6:44048 10.0.11.53:5000 10.0.12.46:36476 - default
test@test:~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops$ 

- Then, we will create authentication policy with STRICT in ecommerce-product namespace for testing.

kubectl apply -f product-mtls.yaml

kubectl get peerauthentication -n ecommerce-product
NAME                     MODE     AGE
product-service-strict   STRICT   49s

$ kubectl describe peerauthentication product-service-strict -n ecommerce-product
Name:         product-service-strict
Namespace:    ecommerce-product
Labels:       <none>
Annotations:  <none>
API Version:  security.istio.io/v1
Kind:         PeerAuthentication
Metadata:
  Creation Timestamp:  2026-11-25T09:13:16Z
  Generation:          1
  Resource Version:    55617
  UID:                 018338ac-9996-407a-9a68-a2c316fe963f
Spec:
  Mtls:
    Mode:  STRICT
  Selector:
    Match Labels:
      App:  product-service
Events:     <none>

After mTLS strict mode,

$ kubectl exec -n mtls-test curl-plaintext -- \
  curl -v --max-time 5 \
  http://product-service.ecommerce-product.svc.cluster.local:80/
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                 Dload  Upload   Total   Spent    Left  Speed
  0     0    0     0    0     0      0      0 --:--:-- --:--:-- --:--:--     0* Host product-service.ecommerce-product.svc.cluster.local:80 was resolved.
* IPv6: (none)
* IPv4: 172.20.219.7
*   Trying 172.20.219.7:80...
* Connected to product-service.ecommerce-product.svc.cluster.local (172.20.219.7) port 80
* using HTTP/1.x
> GET / HTTP/1.1
> Host: product-service.ecommerce-product.svc.cluster.local
> User-Agent: curl/8.12.1
> Accept: */*
> 
* Request completely sent off
* Recv failure: Connection reset by peer
  0     0    0     0    0     0      0      0 --:--:-- --:--:-- --:--:--     0
* closing connection #0
curl: (56) Recv failure: Connection reset by peer
command terminated with exit code 56

- Even labeled mtls-test namespace and deleted existing pod in that namespace and created new wiht previous config.
However, we cannot access product service and the reason is sidecar.istio.io/inject: "false".


cat <<'EOF' > curl-mtls.yaml
apiVersion: v1
kind: Pod
metadata:
  name: curl-mtls
  namespace: mtls-test
  labels:
    app: curl-mtls
  annotations:
    sidecar.istio.io/inject: "true"
spec:
  containers:
  - name: curl
    image: curlimages/curl:8.12.1
    command: ["sleep", "36000"]
EOF

kubectl exec -n mtls-test curl-mtls -c curl -- \
  curl -v --max-time 5 \
  http://product-service.ecommerce-product.svc.cluster.local:80/
