# Python + Nginx Containerized CI/CD Pipeline

A python web application served behind nginx and containerized with docker. defined and run with docker compose, with an automated CI/CD GitHub actions pipeline that builds and publishes image to DockerHub.

nginx default config listens to port 80 so the app reach the site and with proxy_pass http://web:8000; telling Nginx which service to forward traffic to. The app's IP is set to 0.0.0.0 instead of 127.0.0.1 because each Docker container has its own isolated localhost network, so binding to 0.0.0.0 makes port 8000 reachable to the Nginx container. 


## Project Components

app.py is where the web code lives.

nginx handles the request, communicates with the app, and returns a response.

Dockerfile is what creates an image to containerized the app to be able to run to any device.

docker-compose.yml to run multi-container application with a single command, instead of running multiple docker run commands.

ci.yml handle the CI/CD pipeline in GitHub Actions. refs/heads/main to only trigger the deployment on main branch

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
