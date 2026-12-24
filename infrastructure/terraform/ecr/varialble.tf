variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "repositories" {
  type    = set(string)
  default = ["cloudshop-backend", "cloudshop-frontend"]
}

