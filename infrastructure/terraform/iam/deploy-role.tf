locals {
  deploy_region       = "ap-south-1"
  deploy_cluster_name = "cloudshop"
  deploy_subject_prefix = "repo:Sadha19@163633925/github-actions-cloudshop@1495306891"
}

data "aws_caller_identity" "deploy" {}

data "aws_iam_openid_connect_provider" "github_deploy" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "deploy_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github_deploy.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Jobs that declare `environment: dev|prod` get an environment-style subject
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "${local.deploy_subject_prefix}:environment:dev",
        "${local.deploy_subject_prefix}:environment:prod",
      ]
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  name               = "cloudshop-github-deploy"
  assume_role_policy = data.aws_iam_policy_document.deploy_trust.json
}

data "aws_iam_policy_document" "deploy_permissions" {
  statement {
    actions   = ["eks:DescribeCluster"]
    resources = ["arn:aws:eks:${local.deploy_region}:${data.aws_caller_identity.deploy.account_id}:cluster/${local.deploy_cluster_name}"]
  }
}

resource "aws_iam_role_policy" "github_deploy" {
  name   = "eks-describe"
  role   = aws_iam_role.github_deploy.id
  policy = data.aws_iam_policy_document.deploy_permissions.json
}

output "github_deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}
