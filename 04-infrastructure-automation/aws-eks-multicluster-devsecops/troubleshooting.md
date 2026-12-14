Kubernetes nodes status are not ready.

Troubleshooting process:

1 - AWS_PROFILE=demo-microservice kubectl get nodes -o wide
2 - AWS_PROFILE=demo-microservice kubectl describe node ip-10-0-11-149.ec2.internal

Name:               ip-10-0-11-149.ec2.internal
Roles:              <none>
Labels:             beta.kubernetes.io/arch=amd64
                    beta.kubernetes.io/instance-type=t3.medium
                    beta.kubernetes.io/os=linux
                    eks.amazonaws.com/capacityType=ON_DEMAND
                    eks.amazonaws.com/nodegroup=ecommerce-dev-eks-nodes
                    eks.amazonaws.com/nodegroup-image=ami-069787c4f4d0583ff
                    failure-domain.beta.kubernetes.io/region=us-east-1
                    failure-domain.beta.kubernetes.io/zone=us-east-1a
                    k8s.io/cloud-provider-aws=5a513f22ef6fa3cb7e174034cb9a7981
                    kubernetes.io/arch=amd64
                    kubernetes.io/hostname=ip-10-0-11-149.ec2.internal
                    kubernetes.io/os=linux
                    node.kubernetes.io/instance-type=t3.medium
                    topology.k8s.aws/zone-id=use1-az6
                    topology.kubernetes.io/region=us-east-1
                    topology.kubernetes.io/zone=us-east-1a
Annotations:        alpha.kubernetes.io/provided-node-ip: 10.0.11.149
                    node.alpha.kubernetes.io/ttl: 0
                    volumes.kubernetes.io/controller-managed-attach-detach: true
CreationTimestamp:  Thu, 05 Nov 2026 11:03:59 +0400
Taints:             node.kubernetes.io/not-ready:NoExecute
                    node.kubernetes.io/not-ready:NoSchedule
Unschedulable:      false
Lease:
  HolderIdentity:  ip-10-0-11-149.ec2.internal
  AcquireTime:     <unset>
  RenewTime:       Thu, 05 Nov 2026 11:30:02 +0400
Conditions:
  Type             Status  LastHeartbeatTime                 LastTransitionTime                Reason                       Message
  ----             ------  -----------------                 ------------------                ------                       -------
  MemoryPressure   False   Thu, 05 Nov 2026 11:25:15 +0400   Thu, 05 Nov 2026 11:03:56 +0400   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     False   Thu, 05 Nov 2026 11:25:15 +0400   Thu, 05 Nov 2026 11:03:56 +0400   KubeletHasNoDiskPressure     kubelet has no disk pressure
  PIDPressure      False   Thu, 05 Nov 2026 11:25:15 +0400   Thu, 05 Nov 2026 11:03:56 +0400   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            False   Thu, 05 Nov 2026 11:25:15 +0400   Thu, 05 Nov 2026 11:03:56 +0400   KubeletNotReady              container runtime network not ready:

# Here is error  
  NetworkReady=false reason:NetworkPluginNotReady message:Network plugin returns error: cni plugin not initialized

Addresses:
  InternalIP:   10.0.11.149
  InternalDNS:  ip-10-0-11-149.ec2.internal
  Hostname:     ip-10-0-11-149.ec2.internal
Capacity:
  cpu:                2
  ephemeral-storage:  31379436Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             3927880Ki
  pods:               17
Allocatable:
  cpu:                1930m
  ephemeral-storage:  27845546346
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             3372872Ki
  pods:               17
System Info:
  Machine ID:                 ec2c6b990182e0bdeae1c5be73aa2f03
  System UUID:                ec2c6b99-0182-e0bd-eae1-c5be73aa2f03
  Boot ID:                    529d095b-ca70-4a43-b203-607fa7640881
  Kernel Version:             6.18.56-125.164.amzn2023.x86_64
  OS Image:                   Amazon Linux 2023.12.20261102
  Operating System:           linux
  Architecture:               amd64
  Container Runtime Version:  containerd://2.3.7+unknown
  Kubelet Version:            v1.36.5-eks-6e7947a
  Kube-Proxy Version:         
ProviderID:                   aws:///us-east-1a/i-03ed432b2199e5dc1
Non-terminated Pods:          (2 in total)
  Namespace                   Name                CPU Requests  CPU Limits  Memory Requests  Memory Limits  Age
  ---------                   ----                ------------  ----------  ---------------  -------------  ---
  kube-system                 aws-node-zkh9v      50m (2%)      0 (0%)      0 (0%)           0 (0%)         26m
  kube-system                 kube-proxy-559lk    100m (5%)     0 (0%)      0 (0%)           0 (0%)         26m
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests   Limits
  --------           --------   ------
  cpu                150m (7%)  0 (0%)
  memory             0 (0%)     0 (0%)
  ephemeral-storage  0 (0%)     0 (0%)
  hugepages-1Gi      0 (0%)     0 (0%)
  hugepages-2Mi      0 (0%)     0 (0%)
Events:
  Type    Reason          Age   From                   Message
  ----    ------          ----  ----                   -------
  Normal  Synced          26m   cloud-node-controller  Node synced successfully
  Normal  RegisteredNode  26m   node-controller        Node ip-10-0-11-149.ec2.internal event: Registered Node ip-10-0-11-149.ec2.internal in Controller
  Normal  RegisteredNode  18m   node-controller        Node ip-10-0-11-149.ec2.internal event: Registered Node ip-10-0-11-149.ec2.internal in Controller

3 - Check all pods status in namespace=kube-system
AWS_PROFILE=demo-microservice kubectl get pods \
  -n kube-system -o wide

NAME                       READY   STATUS    RESTARTS       AGE    IP            NODE                          NOMINATED NODE   READINESS GATES
aws-node-w8qr2             1/2     Running   11 (60s ago)   31m    10.0.12.72    ip-10-0-12-72.ec2.internal    <none>           <none>
aws-node-zkh9v             1/2     Running   11 (77s ago)   31m    10.0.11.149   ip-10-0-11-149.ec2.internal   <none>           <none>
coredns-74fb95dd57-prxpp   0/1     Pending   0              101m   <none>        <none>                        <none>           <none>
coredns-74fb95dd57-wt2ms   0/1     Pending   0              101m   <none>        <none>                        <none>           <none>
kube-proxy-559lk           1/1     Running   0              31m    10.0.11.149   ip-10-0-11-149.ec2.internal   <none>           <none>
kube-proxy-ttpvh           1/1     Running   0              31m    10.0.12.72    ip-10-0-12-72.ec2.internal    <none>           <none>

The aws-node DaemonSet provides networking for Kubernetes pods through the Amazon VPC CNI plugin. Because both instances have an unhealthy CNI component, kubelet reports that networking is not initialized and marks the nodes NotReady.

aws-node-w8qr2	1/2 Running, 11 restarts	VPC CNI is unhealthy
aws-node-zkh9v	1/2 Running, 11 restarts	VPC CNI is unhealthy

coredns-74fb95dd57-prxpp   0/1     Pending   0              101m   <none>        <none>                        <none>           <none>
coredns-74fb95dd57-wt2ms   0/1     Pending   0              101m   <none>        <none>                        <none>           <none>

4 - Check which CNI container is failing
AWS_PROFILE=demo-microservice kubectl get pod \
  aws-node-zkh9v \
  -n kube-system \
  -o jsonpath='{range .status.containerStatuses[*]}{.name}{" | Ready: "}{.ready}{" | Restarts: "}{.restartCount}{"\n"}{end}'

The result:
aws-eks-nodeagent | Ready: true | Restarts: 0
aws-node | Ready: false | Restarts: 12

5 - Check IAM policy
aws iam list-attached-role-policies \
  --role-name ecommerce-dev-eks-node-role \
  --profile demo-microservice \
  --query 'AttachedPolicies[].PolicyName' \
  --output table

----------------------------------------
|       ListAttachedRolePolicies       |
+--------------------------------------+
|  AmazonEKSWorkerNodePolicy           |
|  AmazonEC2ContainerRegistryPullOnly  |
+--------------------------------------+

As per log, we noticed that VPC CNI IAM policy is missing.


# Error - 02
When we deploy our deployment in related namespace, we encountered the below error.

test@test:~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops$ kubectl describe pod product-service-868b9995fc-2cfm6 -n ecommerce-product
Name:             product-service-868b9995fc-2cfm6
Namespace:        ecommerce-product
Priority:         0
Service Account:  product-sa
Node:             ip-10-0-12-247.ec2.internal/10.0.12.247
Start Time:       Tue, 10 Nov 2026 10:00:59 +0400
Labels:           app=product-service
                  pod-template-hash=868b9995fc
                  topology.kubernetes.io/region=us-east-1
                  topology.kubernetes.io/zone=us-east-1b
                  version=v1
Annotations:      <none>
Status:           Pending
IP:               10.0.12.55
IPs:
  IP:           10.0.12.55
Controlled By:  ReplicaSet/product-service-868b9995fc
Containers:
  product-service:
    Container ID:    
    Image:           122610519603.dkr.ecr.us-east-1.amazonaws.com/ecommerce-dev/product-service:b29b2565ca951529afcefa8412b130b6f37e429b
    Image ID:        
    Port:            5000/TCP
    Host Port:       0/TCP
    SeccompProfile:  RuntimeDefault
    State:           Waiting
      Reason:        CreateContainerConfigError
    Ready:           False
    Restart Count:   0
    Limits:
      cpu:     500m
      memory:  256Mi
    Requests:
      cpu:        100m
      memory:     128Mi
    Liveness:     http-get http://:http/health delay=15s timeout=1s period=20s #success=1 #failure=3
    Readiness:    http-get http://:http/health delay=5s timeout=1s period=10s #success=1 #failure=3
    Environment:  <none>
    Mounts:       <none>
Conditions:
  Type                        Status
  PodReadyToStartContainers   True 
  Initialized                 True 
  Ready                       False 
  ContainersReady             False 
  PodScheduled                True 
Volumes:                      <none>
QoS Class:                    Burstable
Node-Selectors:               <none>
Tolerations:                  node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                              node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type     Reason     Age                From               Message
  ----     ------     ----               ----               -------
  Normal   Scheduled  86s                default-scheduler  Successfully assigned ecommerce-product/product-service-868b9995fc-2cfm6 to ip-10-0-12-247.ec2.internal
  Normal   Pulling    85s                kubelet            Pulling image "122610519603.dkr.ecr.us-east-1.amazonaws.com/ecommerce-dev/product-service:b29b2565ca951529afcefa8412b130b6f37e429b"
  Normal   Pulled     82s                kubelet            Successfully pulled image "122610519603.dkr.ecr.us-east-1.amazonaws.com/ecommerce-dev/product-service:b29b2565ca951529afcefa8412b130b6f37e429b" in 3.657s (3.657s including waiting). Image size: 46499507 bytes.
  Warning  Failed     13s (x7 over 82s)  kubelet            Error: container has runAsNonRoot and image has non-numeric user (appuser), cannot verify user is non-root (pod: "product-service-868b9995fc-2cfm6_ecommerce-product(08775578-112e-4d6f-a30c-619a5978261a)", container: product-service)
  Normal   Pulled     13s (x6 over 81s)  kubelet            Container image "122610519603.dkr.ecr.us-east-1.amazonaws.com/ecommerce-dev/product-service:b29b2565ca951529afcefa8412b130b6f37e429b" already present on machine and can be accessed by the pod

Here is the error message.
"""
  Warning  Failed     13s (x7 over 82s)  kubelet            Error: container has runAsNonRoot and image has non-numeric user (appuser), cannot verify user is non-root (pod: "product-service-868b9995fc-2cfm6_ecommerce-product(08775578-112e-4d6f-a30c-619a5978261a)", container: product-service)
"""
The root cause is "it is not matching "user" on docker image and deployment. We set up "USER appuser" in docker file.
The Kubernetes Kubelet is not allowing the container to start because it cannot verify the UID of the user name appuser from the image metadata.

This usually corresponds to the error container has runAsNonRoot and image has non-numeric user (appuser), cannot verify user is non-root. It happens when the pod sets runAsNonRoot: true but the image’s USER is a name, not a number. You can fix it in either of two ways:

In the Dockerfile: use a numeric UID, for example USER 1000 instead of USER appuser.
In the pod spec: set securityContext.runAsUser: 1000, or another non-zero UID that matches appuser.

Current config:
securityContext:
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  capabilities:
    drop:
      - ALL
  seccompProfile:
    type: RuntimeDefault
  
Change to:

securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  runAsGroup: 10001
  allowPrivilegeEscalation: false
  capabilities:
    drop:
      - ALL
  seccompProfile:
    type: RuntimeDefault
