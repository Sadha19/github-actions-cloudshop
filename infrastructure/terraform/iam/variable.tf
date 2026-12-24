variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "github_owner" {
  type    = string
  default = "Sadha19"
}

variable "github_repo" {
  type    = string
  default = "github-actions-cloudshop"
}

variable "ecr_repositories" {
  type    = list(string)
  default = ["cloudshop-backend", "cloudshop-frontend"]
}
