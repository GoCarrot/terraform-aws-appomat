# Appomat

TODO: Describe this.

For now, let's just say that appomat configures a number of services and tasks for a single application.

## Rake tasks

You can run a one-off rake task on its own instance, with your app's config, using [`omat`](https://github.com/GoCarrot/cli-o-mat). This relies on the `teak-rake@` unit in Teak's base image.

### Setup

1. In your app's terraform, add a `rake` entry to `tasks`:

    ```hcl
    tasks = {
      rake = {
        permit_dev_access = false # no SSH
        # Without dogstatsd, metrics sent from the rake task drop silently.
        enabled_services            = ["datadog-dogstatsd"]
        instance_security_group_ids = local.task_security_group_ids # whatever your DB tasks use
        # Leave iam_policy_arns/iam_policies unset to use the app's default role.
      }
    }
    ```

    If another entry in `tasks` passes template vars in `dropins`, `rake` needs a dropin with the same vars. `tasks` is a map, so leaving `dropins` out fails just like `dropins = {}`: "attribute types must all match for conversion to map". Copying the other entry's dropin works, even if `rake` has no use for the file:

    ```hcl
    dropins = { "/etc/fluent/conf.d/31_db_logs.conf" = local.task_dropin_vars }
    ```

    `boot_scripts` follows the same rule.

2. In your app's image or terraform, add a config_o_mat entry for `teak-rake@`. Without it the rake task runs with no app config. See `teak-rake@` in the base image's README (`GoCarrot/debian13_base`, private).
3. Add `<app>-rake` to your app's deploys (`auto_deploy_no_rollback_services` in `.circleci/config.yml`), apply the terraform, and deploy it before the first run. `--run` uses the launch template's `$Default` version, which only a deploy moves, so later template changes also need a deploy.

### Running

```sh
omat launch <account> <app>-rake --run 'systemctl start teak-rake@<rake-task>'
```

A rake task with args, or with `-` in its name, needs escaping; see the [cli-o-mat README](https://github.com/GoCarrot/cli-o-mat#usage).

`omat` returns once the instance is launched, before the rake task finishes. The instance runs the command, logs its exit status, and powers off, which terminates it. It does that whether the rake task passed or failed.

To see how it went, look in the CloudWatch log group `/teak/server/<environment>/ancillary/systemd`. Other instances log there too; this one's stream name starts with `<app>.rake-`. The rake task's output is there, followed by `command finished: <command> (exit <status>)`. Exit 0 means the rake task succeeded. If that line is missing, don't assume it did.

## Releasing

Merge to `main`, then push a commit to `main` with the subject `Promote to: vX.Y.Z`. CI tests it and, if green, tags it. No such subject, no tag.
