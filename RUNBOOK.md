StartTech Operations Runbook

This is a practical guide for managing and troubleshooting the StartTech application once it is deployed.

--> Checking System Health

Check if the backend is responding:
curl http://starttech-alb-1079095747.us-east-1.elb.amazonaws.com/health

Check if the frontend loads:
curl https://d1uz3cp27s3nzr.cloudfront.net

Check if EC2 instances are running:
aws ec2 describe-instances \
  --region us-east-1 \
  --filters "Name=tag:Name,Values=starttech-backend" \
  --query 'Reservations[*].Instances[*].{ID:InstanceId,State:State.Name}' \
  --output table

Check if instances are healthy in the load balancer:
aws elbv2 describe-target-health \
  --target-group-arn arn:aws:elasticloadbalancing:us-east-1:887930139017:targetgroup/starttech-backend-tg/c7e3cfcdfa75ccf2 \
  --region us-east-1

--> Scaling the Backend Up or Down

If traffic is high and you want more instances running:
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name starttech-asg \
  --desired-capacity 3 \
  --region us-east-1

If things are quiet and you want to scale back down:
aws autoscaling set-desired-capacity \
  --auto-scaling-group-name starttech-asg \
  --desired-capacity 1 \
  --region us-east-1

--> Deploying a Frontend Update

cd ~/much-to-do/Client
npm install
npm run build
aws s3 sync dist/ s3://starttech-frontend-prod2 --delete
aws cloudfront create-invalidation \
  --distribution-id EVT2VGJLVSM4N \
  --paths "/*"

--> Deploying a Backend Update

cd ~/much-to-do/Server/MuchToDo
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t notfunn/starttech-backend:latest \
  --push .

aws autoscaling start-instance-refresh \
  --auto-scaling-group-name starttech-asg \
  --region us-east-1

--> Rolling Back the Backend

If something goes wrong after a deployment, cancel the refresh and push the old image back:

aws autoscaling cancel-instance-refresh \
  --auto-scaling-group-name starttech-asg \
  --region us-east-1

docker pull notfunn/starttech-backend:PREVIOUS-TAG
docker tag notfunn/starttech-backend:PREVIOUS-TAG notfunn/starttech-backend:latest
docker push notfunn/starttech-backend:latest

aws autoscaling start-instance-refresh \
  --auto-scaling-group-name starttech-asg \
  --region us-east-1

--> Checking Logs

Stream live backend logs from CloudWatch:
aws logs tail /starttech/backend --follow --region us-east-1

Filter for errors only:
aws logs filter-log-events \
  --log-group-name /starttech/backend \
  --filter-pattern "ERROR" \
  --region us-east-1

Check what happened on an EC2 instance directly:
aws ec2 get-console-output \
  --instance-id INSTANCE-ID \
  --region us-east-1 \
  --output text | tail -50

--> Destroying Everything

When you are done and want to avoid AWS charges, run this from the terraform folder:

cd ~/starttech-infra/terraform
terraform destroy -auto-approve

This will remove every resource that was created including EC2, S3, ALB, Redis, CloudFront and the VPC.

--> Common Problems and How to Fix Them

Backend showing 502 Bad Gateway
This usually means the Docker image could not run on the EC2 instance. The most common cause is an architecture mismatch. Make sure you build with buildx using the linux/amd64,linux/arm64 platform flag. Also check that your MongoDB URI is correct in terraform.tfvars.

Frontend showing 404 Not Found
The S3 bucket is probably empty. Run the frontend deploy commands above to build and upload the files.

GitHub Actions failing with credential errors
Go to the repo settings on GitHub, open Secrets and variables, and make sure AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY are both added correctly.

Instance refresh stuck
Wait for it to finish naturally. If it has been more than 15 minutes, cancel it and start a fresh one.
