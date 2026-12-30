terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
    restapi = {
      source  = "Mastercard/restapi"
      version = "~> 3.0.1"
    }
  }
}

provider "github" {
}
