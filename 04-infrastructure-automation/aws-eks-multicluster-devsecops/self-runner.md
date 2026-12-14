# When we use free GitLab runner, we got experienced not enough compute minutes problem. So, we decided to build self host runner. We will use AWS EC2 as runner.
sudo gitlab-runner register
$ sudo cat /etc/gitlab-runner/config.toml
concurrent = 1
check_interval = 0
connection_max_age = "15m0s"
shutdown_timeout = 0

[session_server]
  session_timeout = 1800

[[runners]]
  name = "ec2-terraform"
  url = "https://gitlab.com"
  id = 59276870
  token = "glrt-jbMGYSyrYNIRZ-c7gh2lD2M6MQpvOjEKcDoxZ2FmdjQKdDozCnU6Z2ljcWkc.01.1o0zf8dao"
  token_obtained_at = 2026-11-16T07:58:45Z
  token_expires_at = 0001-01-01T00:00:00Z
  executor = "docker"
  [runners.cache]
    MaxUploadedArchiveSize = 0
    [runners.cache.s3]
      AssumeRoleMaxConcurrency = 0
    [runners.cache.gcs]
    [runners.cache.azure]
  [runners.docker]
    tls_verify = false
    image = "alpine:3.23"
    privileged = false
    disable_entrypoint_overwrite = false
    oom_kill_disable = false
    disable_cache = false
    volumes = ["/cache"]
    volume_keep = false
    shm_size = 0
    network_mtu = 0
    security_opt = ["seccomp:unconfined", "apparmor:unconfined"]

$ 

Component	                    Version
EC2 Operating System	        Ubuntu 24.04 LTS
GitLab Runner	                19.5.3
Runner Executor	              Docker
Default Docker Image	        alpine:3.23
Terraform Job Image	          hashicorp/terraform:1.14.0
Application Build Image	      moby/buildkit:rootless