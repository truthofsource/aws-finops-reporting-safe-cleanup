terraform {
  required_version = ">= 1.4"
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "terraform_data" "fixture" {
  input = var.tags

  lifecycle {
    precondition {
      condition = alltrue([
        for key in ["Project", "Environment", "Owner", "ExpiresOn"] :
        try(trimspace(var.tags[key]) != "", false)
      ]) && can(formatdate("YYYY-MM-DD", "${lookup(var.tags, "ExpiresOn", "")}T00:00:00Z"))
      error_message = "Provide Project, Environment, Owner and a valid YYYY-MM-DD ExpiresOn."
    }
  }
}
