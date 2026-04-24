# Udemy Sergii Demianchuk. Source files for the Udemy course

## Setup

1. Install docker according to your's operating system: https://docs.docker.com/engine/install/

2. Install docker-compose according to your's operating system: https://docs.docker.com/compose/install/

3. Run docker compose to bring up docker environment: docker-compose up -d

4. Test page is available on http://localhost:5000/ping

### How to stop and remove container
docker-compose stop

### How to check logs
docker logs udemy_python_app -f
   
### How to check coding standards
docker exec -it udemy_python_app flake8

### How to run tests
docker exec -it udemy_python_app pytest -s

### How to work with terraform
terraform init
terraform apply -var-file ../env.tfvars
terraform destroy -var-file ../env.tfvars

### How get a shell to a container running at Fargate
aws ecs execute-command  \
    	--region eu-central-1 \
    	--cluster stage-nuxt3-ecs-cluster \
    	--task 4a300c9b8e5a4a4fb3eb8e8dc4392789 \
    	--container nuxt3 \
    	--command "/bin/sh" \
    	--interactive

### How to use stress-ng
stress-ng --cpu 8 --timeout 360s
stress-ng --vm 2 --vm-bytes 2G --timeout 120s
