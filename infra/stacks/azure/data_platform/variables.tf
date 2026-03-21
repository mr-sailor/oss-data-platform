variable "project_name" {
  type = string
}

variable "location" {
  type = string
}

variable "env" {
  type = string
}

variable "foundation_state_path" {
  type        = string
  description = "Path to the foundation stack state file."
  default     = "../foundation/terraform.tfstate"
}

# Declared to support shared global tfvars across stacks.
variable "cidr" {
  type    = string
  default = null
}
