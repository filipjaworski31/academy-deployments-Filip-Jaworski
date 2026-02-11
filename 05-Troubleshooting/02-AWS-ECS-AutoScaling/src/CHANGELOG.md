# ECS Troubleshooting - Change Log

**Date:** 17.12.2025  
**Engineer:** Filip  
**Environment:** eu-central-1

---

## Infrastructure Fixes

### 1. ALB Security Group - Missing Ingress Rule

**Problem:** ALB timeout, brak dostępu z internetu

**Fix:**
```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-08a61f8856da34aa9 \
  --protocol tcp --port 80 --cidr 0.0.0.0/0
```

**Evidence:** `curl http://$ALB_DNS` → HTTP 200 OK

---

### 2. Tasks Security Group - Missing Ingress from ALB

**Problem:** Target Group unhealthy, timeout errors

**Fix:**
```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-0572c33adb4321444 \
  --protocol tcp --port 80 --source-group sg-08a61f8856da34aa9
```

**Evidence:** Target health → healthy

---

### 3. Auto Scaling Policy - Missing

**Problem:** Brak polityki auto-scalingu

**Fix:**
```bash
aws application-autoscaling put-scaling-policy \
  --policy-name troubleshoot-ecs-cpu-scaling \
  --policy-type TargetTrackingScaling \
  --target-value 60.0 \
  --metric ECSServiceAverageCPUUtilization
```

**Evidence:** CloudWatch Alarms utworzone (AlarmHigh, AlarmLow)

---

### 4. VPC Endpoints - Missing dla ECR

**Problem:** Tasks PENDING, "dial tcp 10.0.10.115:443: i/o timeout"

**Fix:**
```bash
# Utworzono 4 VPC Endpoints:
- vpce-03ca427b5a2db75f9 (ecr.dkr)
- vpce-0154fe6733811496b (ecr.api)
- vpce-0ecc57ab5b52eb26d (logs)
- vpce-0ef84b6bc7c50513f (s3 Gateway)
```

**Evidence:** VPC Endpoints State: available

---

### 5. Tasks Security Group - Missing HTTPS Ingress

**Problem:** Tasks nie mogą połączyć się z VPC Endpoints

**Fix:**
```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-0572c33adb4321444 \
  --protocol tcp --port 443 --source-group sg-0572c33adb4321444
```

**Evidence:** 3 tasks RUNNING & HEALTHY

---

## Code Fixes

### 08_iam.tf - Created

**Added:**
- aws_iam_role.task_execution
- aws_iam_role_policy_attachment.task_execution_policy
- aws_iam_role.task_role

---

### 11_alb.tf - Added Target Group

**Added:**
- aws_lb_target_group.web
- target_group_arn w ALB Listener

---

### 12_ecs.tf - Fixed Service

**Added:**
- target_group_arn w load_balancer block

---

## Testing Results

**Scale-Out (1→3):** Success, 90 sekund  
**Scale-In (3→1):** Success, 60 sekund  
**Target Group:** 3/3 healthy  
**ALB Access:** HTTP 200 OK

---

## Cost Impact

**Added:**
- VPC Endpoints: ~$23/miesiąc
- Removed dependency: NAT Gateway traffic (~$16 savings)
- Net impact: +$7/miesiąc

**Benefit:** Lepsza reliability, niższe latency, secure connectivity