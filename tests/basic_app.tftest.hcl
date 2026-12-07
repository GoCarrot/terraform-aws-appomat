mock_provider "aws" {
  override_data {
    target = module.tasks["db_migrate"].data.aws_ec2_instance_type.instance-info
    values = {
      "supported_architectures" = ["arm64"]
    }
  }

  override_data {
    target = module.tasks["db_migrate"].data.aws_iam_policy_document.allow_ec2_assume
    values = {
      "json" = "{}"
    }
  }

  override_data {
    target = module.tasks["rake"].data.aws_ec2_instance_type.instance-info
    values = {
      "supported_architectures" = ["arm64"]
    }
  }

  override_data {
    target = module.tasks["rake"].data.aws_iam_policy_document.allow_ec2_assume
    values = {
      "json" = "{}"
    }
  }

  override_data {
    target = module.services["sidekiq"].data.aws_ec2_instance_type.instance-info
    values = {
      "supported_architectures" = ["arm64"]
    }
  }

  override_data {
    target = module.services["sidekiq"].data.aws_iam_policy_document.allow_ec2_assume
    values = {
      "json" = "{}"
    }
  }

  override_data {
    target = module.services["sidekiq-beta"].data.aws_ec2_instance_type.instance-info
    values = {
      "supported_architectures" = ["arm64"]
    }
  }

  override_data {
    target = module.services["sidekiq-beta"].data.aws_iam_policy_document.allow_ec2_assume
    values = {
      "json" = "{}"
    }
  }

  override_data {
    target = data.aws_iam_policy_document.allow_ec2_assume
    values = {
      "json" = "{}"
    }
  }

  override_data {
    target = data.aws_iam_policy.default-policies["ServiceomatBase"]
    values = {
      arn = "arn:aws:iam::123456789012:policy/ServiceomatBase"
    }
  }
}

mock_provider "aws" {
  alias = "meta"

  override_data {
    target = data.aws_ssm_parameters_by_path.core-config
    values = {
      names = [
        "/teak/production/workload-prod/config/core/vpc_id",
        "/teak/production/workload-prod/config/core/dev_access_security_group_id",
        "/teak/production/workload-prod/config/core/break_glass_key_name"
      ]
      values = ["vpc-1230914", "sg-123456", "break-glass"]
    }
  }

  override_data {
    target = module.tasks["db_migrate"].data.aws_ssm_parameter.account-info
    values = {
      value = "{\"prefix\":\"/test\"}"
    }
  }

  override_data {
    target = module.tasks["db_migrate"].data.aws_ssm_parameter.organization-prefix
    values = {
      value = "test"
    }
  }

  override_data {
    target = module.tasks["db_migrate"].data.aws_ssm_parameters_by_path.core-config
    values = {
      names  = ["/test/config/core/config_backup_bucket", "/test/config/core/public_service_subnet_ids"]
      values = ["configbucket", "subnet-1234"]
    }
  }

  override_data {
    target = module.tasks["rake"].data.aws_ssm_parameter.account-info
    values = {
      value = "{\"prefix\":\"/test\"}"
    }
  }

  override_data {
    target = module.tasks["rake"].data.aws_ssm_parameter.organization-prefix
    values = {
      value = "test"
    }
  }

  override_data {
    target = module.tasks["rake"].data.aws_ssm_parameters_by_path.core-config
    values = {
      names  = ["/test/config/core/config_backup_bucket", "/test/config/core/public_service_subnet_ids"]
      values = ["configbucket", "subnet-1234"]
    }
  }

  override_data {
    target = module.services["sidekiq"].data.aws_ssm_parameter.account-info
    values = {
      value = "{\"prefix\":\"/test\"}"
    }
  }

  override_data {
    target = module.services["sidekiq"].data.aws_ssm_parameter.organization-prefix
    values = {
      value = "test"
    }
  }

  override_data {
    target = module.services["sidekiq"].data.aws_ssm_parameters_by_path.core-config
    values = {
      names  = ["/test/config/core/config_backup_bucket", "/test/config/core/public_service_subnet_ids"]
      values = ["configbucket", "subnet-1234"]
    }
  }

  override_data {
    target = module.services["sidekiq-beta"].data.aws_ssm_parameter.account-info
    values = {
      value = "{\"prefix\":\"/test\"}"
    }
  }

  override_data {
    target = module.services["sidekiq-beta"].data.aws_ssm_parameter.organization-prefix
    values = {
      value = "test"
    }
  }

  override_data {
    target = module.services["sidekiq-beta"].data.aws_ssm_parameters_by_path.core-config
    values = {
      names  = ["/test/config/core/config_backup_bucket", "/test/config/core/public_service_subnet_ids"]
      values = ["configbucket", "subnet-1234"]
    }
  }
}

override_module {
  target = module.account-info
  outputs = {
    organization_prefix = "teak"
    environment         = "test"
    account_info = {
      prefix         = "/teak/production/workload-prod"
      canonical_slug = "workload-prod"
    }
  }
}

variables {
  name               = "testapp"
  network_level      = "public"
  instance_type      = "t4g.micro"
  volume_size        = 4
  log_retention_days = 7
}

run "baseline" {
  command = plan

  assert {
    condition     = aws_cloudwatch_log_group.logs["/teak/server/test/service/testapp"].name == "/teak/server/test/service/testapp"
    error_message = "Expected application log group to be created"
  }

  assert {
    condition     = aws_iam_role.role.name == "TestappRole"
    error_message = "Expected default role to have name TestappRole"
  }

  assert {
    condition     = aws_iam_role.role.path == "/teak/service-role/"
    error_message = "Expected default role to be in the /teak/service-role/ path"
  }

  assert {
    condition     = aws_iam_role_policy_attachment.default-policies["ServiceomatBase"].role == aws_iam_role.role.name && aws_iam_role_policy_attachment.default-policies["ServiceomatBase"].policy_arn == "arn:aws:iam::123456789012:policy/ServiceomatBase"
    error_message = "Expected default role to be assigned the ServiceomatBase policy"
  }

  assert {
    condition     = aws_security_group.tag-sg.name == "testapp"
    error_message = "Expected default security group to be created with the name testapp"
  }
}

run "with_task" {
  command = plan

  variables {
    tasks = {
      db_migrate = {
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@db_migrate"
        ]
      }
    }
  }

  assert {
    condition     = module.tasks["db_migrate"].asg.name == "testapp-db_migrate-template"
    error_message = "Expected task ASG to be named testapp-db_migrate-template"
  }

  assert {
    condition     = tolist([for tag in module.tasks["db_migrate"].asg.tag : tag if tag.key == "test:min_size"])[0].value == "0"
    error_message = "Expected test:min_size tag to be 0"
  }

  assert {
    condition     = tolist([for tag in module.tasks["db_migrate"].asg.tag : tag if tag.key == "test:max_size"])[0].value == "0"
    error_message = "Expected test:max_size tag to be 0"
  }
}

# The recipe in the README: a plain `rake` task next to a task with templated dropins (parsnip's shape).
run "with_rake_task" {
  command = plan

  variables {
    tasks = {
      db_migrate = {
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@db_migrate"
        ]
      }
      rake = {
        permit_dev_access = false
        # Same value shape as db_migrate's dropins, or var.tasks fails type conversion (see the README).
        dropins          = { "31_db_logs.conf" = { environment = "test", region = "us-east-1" } }
        enabled_services = ["datadog-dogstatsd"]
      }
    }
  }

  assert {
    condition     = module.tasks["rake"].asg.name == "testapp-rake-template"
    error_message = "Expected the rake task ASG to be named testapp-rake-template, which is what `omat launch <app>-rake` resolves"
  }

  assert {
    condition     = tolist([for tag in module.tasks["rake"].asg.tag : tag if tag.key == "test:max_size"])[0].value == "0"
    error_message = "Expected the rake template to never run instances on its own"
  }

  assert {
    condition     = strcontains(base64decode(module.tasks["rake"].launch_template.user_data), "datadog-dogstatsd.service")
    error_message = "Expected the rake template to enable datadog-dogstatsd"
  }

  assert {
    condition     = try(aws_iam_role.extended["rake"].name, null) == null
    error_message = "Expected the rake task to share the default role, like db_migrate"
  }
}

run "with_custom_role" {
  command = plan

  variables {
    services = {
      sidekiq = {
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@sidekiq"
        ]
      }
      sidekiq-beta = {
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@sidekiq"
        ]

        tags = {
          Environment = "beta"
        }
      }
    }
    tasks = {
      db_migrate = {
        iam_policy_arns = ["arn:aws:iam::123456789012:policy/task-test"]
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@db_migrate"
        ]
      }
    }
  }

  assert {
    condition     = try(aws_iam_role.extended["sidekiq"].name, null) == null
    error_message = "Expected that there would not be an IAM role for the base sidekiq service"
  }

  assert {
    condition     = aws_iam_role.extended["sidekiq-beta"].name == "TestappSidekiq-BetaRole"
    error_message = "Expected an IAM role named TestappSidekiq-BetaRole"
  }

  assert {
    condition     = aws_iam_role.extended["sidekiq-beta"].tags["Environment"] == "beta"
    error_message = "Expected the beta IAM role to have an Environment tag set to beta."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.extended["sidekiq-beta-arn:aws:iam::123456789012:policy/ServiceomatBase"].policy_arn == "arn:aws:iam::123456789012:policy/ServiceomatBase"
    error_message = "Expected an attachment to default given policy"
  }

  assert {
    condition     = aws_iam_role.extended["db_migrate"].name == "TestappDb_migrateRole"
    error_message = "Expected an IAM role named TestappDb_MigrateRole"
  }

  assert {
    condition     = aws_iam_role_policy_attachment.extended["db_migrate-arn:aws:iam::123456789012:policy/task-test"].policy_arn == "arn:aws:iam::123456789012:policy/task-test"
    error_message = "Expected an attachment to our given policy"
  }

  assert {
    condition     = aws_iam_role_policy_attachment.extended["db_migrate-arn:aws:iam::123456789012:policy/ServiceomatBase"].policy_arn == "arn:aws:iam::123456789012:policy/ServiceomatBase"
    error_message = "Expected an attachment to default given policy"
  }
}

run "with_serviceomat_compatible_iam" {
  command = plan

  variables {
    serviceomat_compatible_iam_names    = true
    extended_profiles_use_extended_role = true

    services = {
      sidekiq-beta = {
        component_name = "sidekiq-beta"
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@sidekiq"
        ]

        tags = {
          Environment = "beta"
        }
      }
    }
    tasks = {
      db_migrate = {
        iam_policy_arns = ["arn:aws:iam::123456789012:policy/task-test"]
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@db_migrate"
        ]
      }
    }
  }

  assert {
    condition     = aws_iam_role.extended["sidekiq-beta"].name == "Testapp-Sidekiq-BetaRole"
    error_message = "Expected the serviceomat-style role name Testapp-Sidekiq-BetaRole"
  }

  assert {
    condition     = aws_iam_instance_profile.extended["sidekiq-beta"].name == "Testapp-Sidekiq-BetaInstanceProfile"
    error_message = "Expected the serviceomat-style instance profile name Testapp-Sidekiq-BetaInstanceProfile"
  }

  assert {
    condition     = aws_iam_role.extended["db_migrate"].name == "Testapp-Db_migrateRole"
    error_message = "Expected the serviceomat-style role name Testapp-Db_migrateRole"
  }

  assert {
    condition     = aws_iam_instance_profile.extended["db_migrate"].role == "Testapp-Db_migrateRole"
    error_message = "Expected the extended instance profile to carry the extended role"
  }
}

run "compatible_iam_rejects_base_role_collision" {
  command = plan

  variables {
    serviceomat_compatible_iam_names = true

    services = {
      sidekiq-beta = {
        component_name = ""
        tags           = { Environment = "beta" }
      }
    }
  }

  expect_failures = [aws_iam_role.extended]
}

run "with_named_policies" {
  command = plan

  variables {
    services = {}
    tasks = {
      db_migrate = {
        iam_policies = {
          s3      = "arn:aws:iam::123456789012:policy/s3"
          created = "arn:aws:iam::123456789012:policy/created"
        }
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }

        enabled_services = [
          "teak-testapp@db_migrate"
        ]
      }
    }
  }

  assert {
    condition     = aws_iam_role.extended["db_migrate"].name == "TestappDb_migrateRole"
    error_message = "Expected iam_policies alone to create the extended role"
  }

  assert {
    condition     = aws_iam_role_policy_attachment.extended_named["db_migrate-s3"].policy_arn == "arn:aws:iam::123456789012:policy/s3"
    error_message = "Expected a name-keyed attachment to the given policy"
  }

  assert {
    condition     = aws_iam_role_policy_attachment.extended["db_migrate-arn:aws:iam::123456789012:policy/ServiceomatBase"].policy_arn == "arn:aws:iam::123456789012:policy/ServiceomatBase"
    error_message = "Expected default policies to stay ARN-keyed"
  }
}

run "named_policies_reject_arn_like_names" {
  command = plan

  variables {
    services = {}
    tasks = {
      db_migrate = {
        iam_policies = { "arn:aws:iam::1:policy/x" = "arn:aws:iam::123456789012:policy/x" }
        dropins = {
          "31_db_logs.conf" = { environment = "test", region = "us-east-1" }
        }
        enabled_services = ["teak-testapp@db_migrate"]
      }
    }
  }

  expect_failures = [var.tasks]
}
