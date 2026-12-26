terraform {
   required_version = ">= 1.10"
   backend "s3" {
     bucket         = "cloudshop-tfstate-925931509084"
     key            = "eks/terraform.tfstate"
     region         = "ap-south-1"
     encrypt        = true
     use_lockfile     = true
   }
   required_providers {
     aws = {
       source  = "hashicorp/aws"
       version = ">= 5.0, < 7.0"
     }
   }
}
provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      Project = "cloudshop"
      ManagedBy = "Terraform"
    }
  }
}


data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}


#---------------VPC----------------
module "vpc" {
    source  = "terraform-aws-modules/vpc/aws"
    version = "~> 5.0"

    name = "var.cluster_name"
    cidr = "10.0.0.0/16"
    azs  = local.azs

    public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]
    private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]

    enable_nat_gateway = true
    single_nat_gateway = true
    enable_dns_hostnames = true
    enable_dns_support   = true

    public_subnet_tags = {
        "kubernetes.io/role/elb" = 1
    }

    private_subnet_tags = {
        "kubernetes.io/role/internal-elb" = 1
    }

}
    #-------------------EKS----------------

module "eks" {
    source          = "terraform-aws-modules/eks/aws"
    version         = "~> 20.37"
    cluster_name    = var.cluter_name
    cluster_version = var.cluster_version
    vpc_id          = module.vpc.vpc_id
    subnet_ids      = module.vpc.private_subnets

    
    cluster_endpoint_public_access  = true
    cluster_endpoint_public_access_cidrs = var.api_allowed_cidrs


    enable_cluster_creator_admin_permissions = true
    cluster_addons = {
        coredns = {}
        kube-proxy = {}
        vpc-cni = {before_create = true}
        eks-pod-identity-agent = {}
    }
    eks_managed_node_groups = {
        default = {
            ami_type = "AL2023_x86_64_STANDARD"
            instance_type = ["t3.medium"]
            desired_capacity = 2
            max_capacity     = 3
            min_capacity     = 1
        }

    }

}

output "cluster_name" {
    value = module.eks.cluster_name
    }   
output "cluster_kubeconfig" {
    value ="aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "vpc_id" {
    value = module.vpc.vpc_id
}