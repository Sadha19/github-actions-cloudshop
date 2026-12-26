terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  backend "s3" {
    bucket         = "cloudshop-tfstate-925931509084"
    key            = "ecr/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    use_lockfile     = true
  }
}

provider "aws" {
  region = var.region
}

resource "aws_ecr_repository" "cloudshop" {
  for_each = var.repositories

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
  image_scanning_configuration {
    scan_on_push = true

  }
  encryption_configuration {
    encryption_type = "AES256"
  }
}

resource "aws_ecr_lifecycle_policy" "cloudshop" {
  for_each   = aws_ecr_repository.cloudshop
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only latest 20 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 20
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

output "repository_urls" {
  value = { for k, r in aws_ecr_repository.cloudshop : k => r.repository_url }
}