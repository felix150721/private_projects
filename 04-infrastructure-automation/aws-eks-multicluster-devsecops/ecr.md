Container Image CI/CD Automation

1- Checking connection to docker hub
On self-runner

github-runner@ip-10-20-2-242:~$ docker ps
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
github-runner@ip-10-20-2-242:~$

When run "docker ps", found that permission issue.
Thus, check current permission:

id github-runner

ls -l /var/run/docker.sock
Result : srw-rw---- 1 root docker 0 Dec 21 05:04 /var/run/docker.sock

getent group docker
Result : docker:x:113: #We have docker group. But, there is no member in this group.

Swap to root user!
sudo usermod -aG docker github-runner

2- Prepare python file for image pull/push 

3- Need to create role and permission for that

Trust relationship:

{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "GitHubActionsOIDCTrust",
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::122610519603:oidc-provider/token.actions.githubusercontent.com"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
                    "token.actions.githubusercontent.com:sub": "repo:xxxxx/xxx@12345678:ref:refs/heads/main"
                }
            }
        }
    ]
}

Role name: runner-role
Attached policy : runner-policy

Register variable on Github:
GitHub → Settings → Secrets and variables → Actions → Variables → New repository variable



