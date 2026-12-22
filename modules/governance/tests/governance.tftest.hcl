# Each run breaks one rule, so removing any single rule makes a test fail.
mock_provider "azurerm" {
  mock_resource "azurerm_policy_definition" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/mock"
    }
  }

  mock_resource "azurerm_subscription_policy_assignment" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/mock"
    }
  }
}

variables {
  subscription_guid = "00000000-0000-0000-0000-000000000000"
  required_tags     = ["owner", "costcenter"]
  enforcement_mode  = "DoNotEnforce"
  policy_exemptions = {}
}

run "accepts_a_complete_exemption" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  assert {
    condition     = length(azurerm_subscription_policy_exemption.this) == 1
    error_message = "A complete exemption must be accepted."
  }
}

run "rejects_removing_a_required_tag" {
  command = plan

  variables {
    required_tags = ["owner"]
  }

  expect_failures = [var.required_tags]
}

run "rejects_an_unknown_enforcement_mode" {
  command = plan

  variables {
    enforcement_mode = "Sometimes"
  }

  expect_failures = [var.enforcement_mode]
}

run "rejects_a_badly_formatted_expiry" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "next month"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_impossible_expiry_date" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-02-30T00:00:00Z"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_exemption_without_a_reason" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "  "
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_exemption_without_a_requester" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = ""
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_invalid_exemption_key" {
  command = plan

  variables {
    policy_exemptions = {
      "Bad_Key" = {
        assignment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_assignment_outside_a_subscription" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/providers/Microsoft.Management/managementGroups/root/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  expect_failures = [var.policy_exemptions]
}

run "rejects_an_exemption_for_another_subscription" {
  command = plan

  variables {
    policy_exemptions = {
      waiver = {
        assignment_id = "/subscriptions/99999999-9999-9999-9999-999999999999/providers/Microsoft.Authorization/policyAssignments/require-storage-https-only"
        display_name  = "Temporary waiver"
        requested_by  = "app-team"
        justification = "Migrating a legacy app"
        review_by     = "platform-lead"
        expires_on    = "2027-03-01T00:00:00Z"
      }
    }
  }

  expect_failures = [terraform_data.policy_exemption_subscription_guard]
}
