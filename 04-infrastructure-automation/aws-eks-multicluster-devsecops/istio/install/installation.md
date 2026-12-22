# Installation
istioctl --context=microservices-eks install \
  -f istio/install/istio-operator.yaml \
  --skip-confirmation

# Verification
$ kubectl get pods,svc,deploy -n istio-system
NAME                                        READY   STATUS    RESTARTS   AGE
pod/istio-egressgateway-576b47cf8f-zc6l4    1/1     Running   0          2m50s
pod/istio-ingressgateway-6f78b7d86d-v4n7z   1/1     Running   0          2m50s
pod/istiod-59c7b4f788-4zcgc                 1/1     Running   0          2m58s

NAME                                  TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)                                 AGE
service/istio-egressgateway           ClusterIP   172.20.94.206   <none>        80/TCP,443/TCP                          2m51s
service/istio-ingressgateway          ClusterIP   172.20.61.216   <none>        15021/TCP,80/TCP,443/TCP                2m50s
service/istiod                        ClusterIP   172.20.201.3    <none>        15010/TCP,15012/TCP,443/TCP,15014/TCP   2m58s
service/istiod-revision-tag-default   ClusterIP   172.20.225.43   <none>        15010/TCP,15012/TCP,443/TCP,15014/TCP   2m36s

NAME                                   READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/istio-egressgateway    1/1     1            1           2m52s
deployment.apps/istio-ingressgateway   1/1     1            1           2m51s
deployment.apps/istiod                 1/1     1            1           3m1s

$ istioctl version
client version: 1.32.2
control plane version: 1.32.2
data plane version: 1.32.2 (2 proxies)

2 Proxies:
1. istio-ingressgateway
2. istio-egressgateway

$ istioctl proxy-status
NAME                                                   CLUSTER        ISTIOD                      VERSION     SUBSCRIBED TYPES
istio-egressgateway-576b47cf8f-zc6l4.istio-system      Kubernetes     istiod-59c7b4f788-4zcgc     1.32.2      3 (CDS,LDS,EDS)
istio-ingressgateway-6f78b7d86d-v4n7z.istio-system     Kubernetes     istiod-59c7b4f788-4zcgc     1.32.2      3 (CDS,LDS,EDS)

# Check before sidecar enable
$ kubectl get ns details --show-labels
NAME      STATUS   AGE     LABELS
details   Active   3h18m   istio-injection=disabled,kubernetes.io/metadata.name=details

# Rollout restart
kubectl rollout restart deployment/details-v1 -n details