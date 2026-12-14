Command	                                Purpose
kubectl config current-context	        See the active cluster
kubectl config get-contexts	            List configured clusters
kubectl config view --minify	        View the current kubeconfig
aws eks update-kubeconfig	            Create or update EKS kubeconfig
kubectl get nodes	                    Verify EKS connectivity
kubectl auth can-i	                    Test Kubernetes permissions


kubectl config use-context arn:aws:eks:<region>:<account-id>:cluster/<cluster-name>

aws eks update-kubeconfig --region <region> --name <cluster-name> --alias <short-name>

aws eks update-kubeconfig --region us-east-1 --name ecommerce-dev-eks --alias ecommerce-dev-eks

kubectl config use-context ecommerce-dev-eks

# To check up cluster status
aws eks describe-cluster \
  --name ecommerce-dev-eks \
  --region us-east-1 \
  --profile demo-microservice \
  --query 'cluster.status'

# Checking Current Kubernetes Identity
kubectl config current-context 
kubectl config view --minify
aws sts get-caller-identity

aws eks describe-cluster \
  --name ecommerce-dev-eks \
  --region us-east-1 \
  --profile demo-microservice \
  --query 'cluster.endpoint' \
  --output text

kubectl config get-clusters
kubectl config get-users
kubectl config delete-cluster <cluster-name>
kubectl config delete-user <user-name>

To delete clusters,
for c in $(kubectl config get-clusters | grep eks); do
  kubectl config delete-cluster "$c"
done

for c in $(kubectl config get-clusters); do
  kubectl config delete-cluster "$c"
done
