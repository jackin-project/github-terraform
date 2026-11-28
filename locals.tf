# SPDX-FileCopyrightText: 2026 Alexey Zhokhov
# SPDX-License-Identifier: Apache-2.0

# Canonical check templates: the required checks and the app that posts each.
# Terraform requires variable defaults to be literals, so inventory entries in
# variables.tf repeat these values verbatim; keep both in sync.
# 15368 = github-actions, 974774 = dco-2 (cncf DCO-2). Templates are the documented copy-paste source for adding
# a repo (see README.md).
locals {
  check_templates = {
    standard = {
      required_checks     = ["Required", "DCO"]
      required_check_apps = { Required = 15368, DCO = 974774 }
    }
    policy = {
      required_checks     = ["Policy"]
      required_check_apps = { Policy = 15368 }
    }
  }
}
