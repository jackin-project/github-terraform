# SPDX-FileCopyrightText: 2026 Alexey Zhokhov
# SPDX-License-Identifier: Apache-2.0

variable "github_organization" {
  description = "GitHub organization that owns the managed repositories"
  type        = string
  default     = "jackin-project"
}

variable "github_token" {
  description = "GitHub token for the github provider; null falls back to GITHUB_TOKEN env"
  type        = string
  default     = null
  sensitive   = true
}

variable "repository_policies" {
  description = "Authoritative map of managed repository names to their protection policy configuration"
  type = map(object({
    visibility                    = string # "public" | "private"
    required_checks               = list(string)
    required_check_apps           = optional(map(number), {}) # check context => id of the app that must post it
    strict_required_status_checks = optional(bool, false)     # require the branch to be up to date before merging
    no_ci_reason                  = optional(string)
  }))
  default = {
    # The current Velnor CI aggregator is Required, posted by GitHub Actions
    # (app id 15368); DCO is posted by the cncf DCO-2 app (app id 974774).
    # Every required check is pinned to its app so that no other job, app or
    # commit status can satisfy it. Ids come from live check-runs
    # (gh api repos/<repo>/commits/<sha>/check-runs --jq '.check_runs[] | {name, app: .app.slug, id: .app.id}').
    "homebrew-tap" = {
      visibility = "public"
      # "Review completion" (jackin-review-completion app, old velnor-actions adapter) is no longer
      # required: it failed on every PR, so no PR could merge without a bypass (owner decision
      # 2026-11-28; replacement tracked in tailrocks/velnor-new#3112).
      required_checks               = ["Required", "DCO"]
      required_check_apps           = { Required = 15368, DCO = 974774 }
      strict_required_status_checks = true
    }
    "jackin" = {
      visibility                    = "public"
      required_checks               = ["Required", "DCO"]
      required_check_apps           = { Required = 15368, DCO = 974774 }
      strict_required_status_checks = true
    }
    "jackin-agent-smith" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    "jackin-dev" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    "github-terraform" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    "jackin-marketplace" = {
      visibility          = "public"
      required_checks     = ["Policy"]
      required_check_apps = { Policy = 15368 }
    }
    "jackin-role-action" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    "jackin-sentinel" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    "jackin-the-architect" = {
      visibility          = "public"
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
  }

  validation {
    condition = alltrue([
      for name, config in var.repository_policies :
      contains(["public", "private"], config.visibility)
    ])
    error_message = "visibility must be either 'public' or 'private'."
  }

  validation {
    condition = alltrue([
      for name, config in var.repository_policies :
      (
        length(config.required_checks) > 0
        && alltrue([for c in config.required_checks : trimspace(c) != ""])
        && config.no_ci_reason == null
        ) || (
        length(config.required_checks) == 0
        && config.no_ci_reason != null
        && trimspace(config.no_ci_reason) != ""
      )
    ])
    error_message = "Each entry must satisfy: non-empty blank-free required_checks with null no_ci_reason, XOR empty checks with non-empty no_ci_reason."
  }

  validation {
    condition = alltrue([
      for name, config in var.repository_policies :
      alltrue([for c in keys(config.required_check_apps) : contains(config.required_checks, c)])
    ])
    error_message = "required_check_apps may only name contexts listed in required_checks."
  }

  validation {
    condition = alltrue([
      for name, config in var.repository_policies :
      alltrue([for c in config.required_checks : coalesce(lookup(config.required_check_apps, c, null), 0) > 0])
    ])
    error_message = "Every required check must be pinned to the app that posts it in required_check_apps, with a positive app id."
  }

  validation {
    condition = alltrue([
      for name, config in var.repository_policies :
      !contains(config.required_checks, "DCO") || lookup(config.required_check_apps, "DCO", null) == 974774
    ])
    error_message = "Every repository that requires DCO must pin it to the cncf DCO-2 app (id 974774)."
  }
}
