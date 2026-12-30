
variable "resource_group_name" {
  description = "Existing trainer-provided Azure Resource Group"
  type        = string
  default     = "RG-Birlasoft29"
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "centralindia"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "ecosort"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
