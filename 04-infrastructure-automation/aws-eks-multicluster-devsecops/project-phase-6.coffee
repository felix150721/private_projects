Deploy Our E-Commerce Application to Amazon EKS

We've completed the main AWS infrastructure. Now we'll move from infrastructure provisioning to application deployment.
We'll keep the existing VPC CNI, CoreDNS, and kube-proxy configurations unchanged as a default installation.

Create directory and files for applications.
cd ~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops

# Step 1 — Create all application directories
mkdir -p apps/{frontend,product-service,cart-service,order-service,user-service,payment-service}/app

# Step 2 — Create Dockerfiles
touch apps/{frontend,product-service,cart-service,order-service,user-service,payment-service}/Dockerfile

# Step 3 — Create the Kubernetes manifests directory
mkdir -p k8s

# Build our microservices
apps/product-service/
├── Dockerfile
├── requirements.txt
└── app/
    └── main.py

# Create the files
cd ~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops

mkdir -p apps/product-service/app apps/product-service/tests

touch apps/product-service/app/main.py
touch apps/product-service/requirements.txt
touch apps/product-service/tests/test_main.py
touch apps/product-service/.dockerignore

apps/
└── product-service/
    ├── Dockerfile
    ├── .dockerignore
    ├── requirements.txt
    ├── app/
    │   └── main.py
    └── tests/
        └── test_main.py


Dockerfile explanation
Instruction	Why we need it
FROM python:3.12-slim	Uses a relatively small official Python base image
WORKDIR /app	Defines where application files live
COPY requirements.txt .	Copies our dependency list
RUN pip install	Installs Flask and Gunicorn
COPY app/ ./app/	Copies our API code
USER appuser	Avoids running the application as root
EXPOSE 5000	Documents the application's port
CMD	Starts the Gunicorn server


# Verify the source code
Since we want to use GitLab CI/CD for builds and deployments, we won't execute docker build locally.
We can still check that the required files exist by the below command.

find apps/product-service -type f | sort

# let commit the Product Service source code

git status
git add apps/product-service/
git commit -m "Add product service Flask application and Dockerfile"

# How can we protect service push to GitLab

Workflow : GitLab Repository >> Run Product Service Tests >> Scan Dependencies and Secrets >> Build Docker Image >> Scan Container Image >> Push Image to Amazon ECR

We will use:
- AWS authentication: GitLab OIDC, without long-lived AWS access keys.
- ECR repository: ecommerce-dev/product-service
- Image tagging: Git commit SHA.
- Security: Automated dependency, secret, and image scanning.
- Deployment: GitLab CI/CD, not local Docker builds.

