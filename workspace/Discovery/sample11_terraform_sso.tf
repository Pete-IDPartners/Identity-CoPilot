# AWS SSO Permission Sets for the FinOps organization
# Terraform configuration defining who can do what across AWS accounts
# Author: Cloud Platform Team
# Date: 2026-02-10

# --------------------
# Finance Team - Read-only access to billing and cost data across all accounts
# --------------------
resource "aws_ssoadmin_permission_set" "finance_readonly" {
  name             = "FinanceReadOnly"
  description      = "Read-only access to billing, Cost Explorer, and budgets"
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT4H"  # 4-hour sessions max

  tags = {
    Team = "Finance"
    Risk = "Low"
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "finance_billing" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.finance_readonly.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AWSBillingReadOnlyAccess"
}

resource "aws_ssoadmin_managed_policy_attachment" "finance_cost_explorer" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.finance_readonly.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AWSCostAndUsageReportReadOnlyAccess"
}

# --------------------
# DevOps Team - Full access to non-production accounts, read-only in production
# --------------------
resource "aws_ssoadmin_permission_set" "devops_nonprod" {
  name             = "DevOpsNonProd"
  description      = "Full administrative access to development and staging accounts"
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT8H"  # 8-hour sessions for dev work
}

resource "aws_ssoadmin_managed_policy_attachment" "devops_admin_nonprod" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.devops_nonprod.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_ssoadmin_permission_set" "devops_prod" {
  name             = "DevOpsProdReadOnly"
  description      = "Read-only access to production accounts. Changes require change management approval and are deployed via CI/CD."
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT2H"  # Short sessions in prod - 2 hours max

  tags = {
    Team = "DevOps"
    Risk = "High"
    RequiresChangeManagement = "true"
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "devops_readonly_prod" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.devops_prod.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# --------------------
# Security Team - Full access everywhere including GuardDuty, SecurityHub, IAM
# MFA is required for all security team sessions
# --------------------
resource "aws_ssoadmin_permission_set" "security_admin" {
  name             = "SecurityAdmin"
  description      = "Full security administration across all accounts. Requires MFA."
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT4H"

  tags = {
    Team = "Security"
    Risk = "Critical"
    MFARequired = "true"
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "security_full" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.security_admin.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# --------------------
# Incident Responder - Emergency break-glass access to production
# Only available during active incidents, must be requested via PagerDuty
# Sessions are limited to 1 hour and all actions are logged to a separate audit trail
# --------------------
resource "aws_ssoadmin_permission_set" "incident_responder" {
  name             = "IncidentResponder"
  description      = "Emergency production access during active incidents. 1-hour sessions. All actions audited."
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT1H"  # 1-hour emergency sessions only

  tags = {
    Team = "OnCall"
    Risk = "Critical"
    MFARequired = "true"
    RequiresIncidentTicket = "true"
    AuditTrail = "enhanced"
  }
}

resource "aws_ssoadmin_managed_policy_attachment" "incident_admin" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.incident_responder.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# --------------------
# Third-party auditor - Temporary read-only access, scoped to specific accounts
# Access expires after 30 days and cannot be renewed without re-approval
# Cannot access IAM, secrets, or encryption key material
# --------------------
resource "aws_ssoadmin_permission_set" "external_auditor" {
  name             = "ExternalAuditor"
  description      = "Time-limited read-only access for external auditors. No IAM, Secrets Manager, or KMS access."
  instance_arn     = data.aws_ssoadmin_instances.main.arns[0]
  session_duration = "PT2H"

  tags = {
    Team = "External"
    Risk = "Medium"
    MaxDurationDays = "30"
    RequiresApproval = "CISO"
  }
}

# Custom inline policy to deny sensitive service access
resource "aws_ssoadmin_permission_set_inline_policy" "auditor_deny_sensitive" {
  instance_arn       = data.aws_ssoadmin_instances.main.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.external_auditor.arn

  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyIAMAccess"
        Effect = "Deny"
        Action = "iam:*"
        Resource = "*"
      },
      {
        Sid    = "DenySecretsAccess"
        Effect = "Deny"
        Action = "secretsmanager:*"
        Resource = "*"
      },
      {
        Sid    = "DenyKMSAccess"
        Effect = "Deny"
        Action = ["kms:Decrypt", "kms:GenerateDataKey", "kms:CreateKey", "kms:ScheduleKeyDeletion"]
        Resource = "*"
      }
    ]
  })
}
