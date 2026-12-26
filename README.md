# Python + Nginx Containerized CI/CD Pipeline

## Architecture

```text
                            [ Developer Push ]
                                    |
                                    v
                        [ GitHub Repository ]
                            /           \
        (CI/CD trigger)    /             \  (git clone via user_data)
                          v               v
            [ GitHub Actions CI]    [ AWS EC2 (Terraform)] <--- [ User Browser :80]                     |                       |
            (build & push :latest)  [ Nginx Reverse Proxy :80 ]
                     |                       |
                     v              [ Python App Container :8000 ]
                [ Docker Hub]

```

A python web application served behind nginx and containerized with docker. defined and run with docker compose, with an automated CI/CD GitHub actions pipeline that builds and publishes image to DockerHub.

nginx default config listens to port 80 so the app reach the site and with proxy_pass http://web:8000; telling Nginx which service to forward traffic to. The app's IP is set to 0.0.0.0 instead of 127.0.0.1 because each Docker container has its own isolated localhost network, so binding to 0.0.0.0 makes port 8000 reachable to the Nginx container. 


## Project Components

app.py is where the web code lives.

nginx handles the request, communicates with the app, and returns a response.

Dockerfile is what creates an image to containerized the app to be able to run to any device.

docker-compose.yml to run multi-container application with a single command, instead of running multiple docker run commands.

ci.yml handle the CI/CD pipeline in GitHub Actions. refs/heads/main to only trigger the deployment on main branch

terraform/main.tf is use as cloud provisions of the AWS infrastructure in ap-southeast-1 (Singapore) to host the containerized application on a free tier EC2 instance.


## Steps to Run the App

1. clone the repository
```bash
git clone git@github.com:McLei20/python-nginx-pipeline.git
cd python-nginx-pipeline
```

2. build and start the container
```bash
docker compose up -d --build
```

3. verify the application
```bash
curl http://localhost
```

## Cloud Infrastructure (Terraform & AWS)

data "aws_ami" dynamically queries Canonical's latest official Ubuntu 24.04 LTS AMI instead of hardcoding an AMI ID.

aws_security_group and VPC security group rules open inbound port 80 (HTTP) for nginx and restrict inbound port 22(SSH) to a single admin IP (/32)

aws_key_pair registers an SSH public key so the instance can be accessed for debugging 

aws_instance launches a t3.micro Ubuntu server and runs a user_data startup script on boot to install Docker Engine, clone this repository , and start both containers via `docker compose up -d --build`

### Steps to Deploy to AWS 

1. Navigate to the Terraform directory and initialize the provider:
```bash
cd terraform
terraform init
```
2. Preview and apply the infrastructure:
```bash
terraform plan
terraform apply 
```
3. Verify the live deployment using the public_ip output:
```bash
curl http://<public_ip>
```
4. Tear down all AWS resources when finished testing:
```bash
terraform destroy
```

### Troubleshooting & Lessons Learned

Symptom: After `terraform apply`, `curl` to the EC2 public IP failed and `docker ps -a` showed 0 containers running

Root Cause: SSHing into the instance and checking /var/log/cloud-init-output.log revealed pull access denied because `user_data` referenced to wrong Docker Hub image name

Fix: `user_data` in `terraform/main.tf` to clone the GitHub repository and run `docker compose up -d --build`, with `user_data_replace_on_change = true` so Terraform recreates the instance on script changes.

Verification: Confirmed both `app-web-1` and `app-nginx-1` were running via `docker ps -a` and verified the live response at `http://<public_ip>` 
