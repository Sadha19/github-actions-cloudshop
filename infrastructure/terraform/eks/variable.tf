variable "region" {
  type        = string
  default     = "ap-south-1"
}

variable "cluter_name" {
  type        = string
  default     = "cloudshop"
}

variable "cluster_version" {
  type        = string
  default     = "1.35"
}

variable "api_allowed_cidrs" {
  type        = list(string)
  default     = ["1.38.110.220/32"]
}

