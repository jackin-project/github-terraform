# SPDX-FileCopyrightText: 2026 Alexey Zhokhov
# SPDX-License-Identifier: Apache-2.0

variable "repository_policies" {
  description = "Map of repository names to their protection policy configurations"
  type = map(object({
    visibility                    = string # "public" | "private"
    required_checks               = list(string)
    required_check_apps           = optional(map(number), {}) # check context => id of the app that must post it
    strict_required_status_checks = optional(bool, false)     # require the branch to be up to date before merging
    no_ci_reason                  = optional(string)
  }))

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
