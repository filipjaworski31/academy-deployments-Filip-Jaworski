1. Test dostępności ALB (zewnętrzny dostęp)
# Pobierz ALB DNS
ALB_DNS=$(aws elbv2 describe-load-balancers --names troubleshoot-ecs-alb --query 'LoadBalancers[0].DNSName' --output text --region eu-central-1)

echo "ALB DNS: $ALB_DNS"

# Test HTTP - powinien zwrócić 200 OK z Nginx
curl -v http://$ALB_DNS

2. Target Group Health (wszystkie healthy)
aws elbv2 describe-target-health \
  --target-group-arn $(aws elbv2 describe-target-groups --names troubleshoot-ecs-web-tg --query 'TargetGroups[0].TargetGroupArn' --output text --region eu-central-1) \
  --region eu-central-1 \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State]' \
  --output table

3. ECS Service - stan obecny
aws ecs describe-services \
  --cluster troubleshoot-ecs-cluster \
  --services troubleshoot-ecs-web \
  --region eu-central-1 \
  --query 'services[0].{Desired:desiredCount,Running:runningCount,Pending:pendingCount,Status:status}' \
  --output table

4. ECS Tasks - wszystkie RUNNING i HEALTHY
aws ecs describe-tasks \
  --cluster troubleshoot-ecs-cluster \
  --tasks $(aws ecs list-tasks --cluster troubleshoot-ecs-cluster --service-name troubleshoot-ecs-web --query 'taskArns' --output text --region eu-central-1) \
  --region eu-central-1 \
  --query 'tasks[*].{TaskID:taskArn,Status:lastStatus,Health:healthStatus,Started:startedAt}' \
  --output table

5. Auto Scaling Policy (poprawnie skonfigurowana)
aws application-autoscaling describe-scaling-policies \
  --service-namespace ecs \
  --resource-id service/troubleshoot-ecs-cluster/troubleshoot-ecs-web \
  --region eu-central-1 \
  --query 'ScalingPolicies[*].{Name:PolicyName,Type:PolicyType,Target:TargetTrackingScalingPolicyConfiguration.TargetValue}' \
  --output table

6. CloudWatch Alarms dla Auto Scaling
aws cloudwatch describe-alarms \
  --alarm-name-prefix "TargetTracking-service/troubleshoot-ecs-cluster" \
  --region eu-central-1 \
  --query 'MetricAlarms[*].{Name:AlarmName,State:StateValue}' \
  --output table

7. VPC Endpoints (sprawdzenie czy istnieją)
aws ec2 describe-vpc-endpoints \
  --filters "Name=vpc-id,Values=$(aws ec2 describe-vpcs --filters 'Name=tag:Name,Values=troubleshoot-ecs-vpc' --query 'Vpcs[0].VpcId' --output text --region eu-central-1)" \
  --region eu-central-1 \
  --query 'VpcEndpoints[*].{Service:ServiceName,State:State}' \
  --output table

8. Security Groups - sprawdzenie ingress rules
# ALB SG - powinien mieć port 80 z internetu
aws ec2 describe-security-groups \
  --group-ids $(aws ec2 describe-security-groups --filters "Name=group-name,Values=troubleshoot-ecs-alb-sg" --query 'SecurityGroups[0].GroupId' --output text --region eu-central-1) \
  --region eu-central-1 \
  --query 'SecurityGroups[0].IpPermissions[*].{Port:FromPort,Source:CidrIp}' \
  --output table

# Tasks SG - powinien mieć port 80 z ALB i port 443 dla VPC Endpoints
aws ec2 describe-security-groups \
  --group-ids $(aws ec2 describe-security-groups --filters "Name=group-name,Values=troubleshoot-ecs-tasks-sg" --query 'SecurityGroups[0].GroupId' --output text --region eu-central-1) \
  --region eu-central-1 \
  --query 'SecurityGroups[0].IpPermissions[*].{Port:FromPort,Source:UserIdGroupPairs[0].GroupId}' \
  --output table

9. DEMO: Test Scale-Out (na żywo)
echo "=== Aktualny stan ==="
aws ecs describe-services --cluster troubleshoot-ecs-cluster --services troubleshoot-ecs-web --query 'services[0].[desiredCount,runningCount]' --output table --region eu-central-1

echo "=== Zwiększam do 3 tasków ==="
aws ecs update-service --cluster troubleshoot-ecs-cluster --service troubleshoot-ecs-web --desired-count 3 --region eu-central-1 > /dev/null

echo "=== Czekam 30 sekund ==="
sleep 30

echo "=== Nowy stan ==="
aws ecs describe-services --cluster troubleshoot-ecs-cluster --services troubleshoot-ecs-web --query 'services[0].[desiredCount,runningCount,pendingCount]' --output table --region eu-central-1

echo "=== Taski ==="
aws ecs describe-tasks \
  --cluster troubleshoot-ecs-cluster \
  --tasks $(aws ecs list-tasks --cluster troubleshoot-ecs-cluster --service-name troubleshoot-ecs-web --query 'taskArns' --output text --region eu-central-1) \
  --region eu-central-1 \
  --query 'tasks[*].{Status:lastStatus,Health:healthStatus}' \
  --output table

10. DEMO: Test Scale-In (na żywo)
echo "=== Zmniejszam do 1 taska ==="
aws ecs update-service --cluster troubleshoot-ecs-cluster --service troubleshoot-ecs-web --desired-count 1 --region eu-central-1 > /dev/null

echo "=== Czekam 30 sekund ==="
sleep 30

echo "=== Końcowy stan ==="
aws ecs describe-services --cluster troubleshoot-ecs-cluster --services troubleshoot-ecs-web --query 'services[0].[desiredCount,runningCount]' --output table --region eu-central-1