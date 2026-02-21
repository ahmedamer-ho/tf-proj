variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "enable_irsa" {
  description = "Enable EKS OIDC / IRSA (must be true for IRSA to work)"
  type        = bool
  default     = true
}