# Appomat

TODO: Describe this.

For now, let's just say that appomat configures a number of services and tasks for a single application.

## Rake tasks

To run one-off rake tasks with a service's config, declare a task named `rake`. `omat launch <account> <app>-rake --run 'systemctl start teak-rake@<task>'` finds its launch template by that name, runs the task through the base image's `teak-rake@` unit, and powers the instance off. Tasks with args or `-` in them need `systemd-escape`; see the omat README.

`--run` launches the template's `$Default` version, which Deployomat sets when a deploy finishes. Add `rake` to the service's deploys and deploy it once before the first run.

```hcl
tasks = {
  rake = {
    permit_dev_access = false # no SSH; output goes to CloudWatch
    # Without dogstatsd, metrics sent from the task drop silently.
    enabled_services            = ["datadog-dogstatsd"]
    instance_security_group_ids = local.task_security_group_ids # whatever your DB tasks use
    # Leave iam_policy_arns/iam_policies unset to share the default role, like any other task.
    # If other tasks have templated dropins, give this one a dropin with the same value shape (see below).
  }
}
```

The `rake` template does nothing on its own. Launch it without `--run` and the instance just sits there.

`tasks` is a map, so every task's `dropins` values must share one type shape. A `rake` task with `dropins = {}` next to a `db_migrate` with `{ environment = ..., region = ... }` fails with "attribute types must all match for conversion to map". Give it a dropin with the same vars.

The service also needs a config_o_mat entry for `teak-rake@`, or rake boots without service config; see the base image's README.

## Releasing

Merge to `main`, then push a commit to `main` with the subject `Promote to: vX.Y.Z`. CI tests it and, if green, tags it. No such subject, no tag.
