# Appomat

TODO: Describe this.

For now, let's just say that appomat configures a number of services and tasks for a single application.

## Adding a task

A task is a one-off or periodic job that runs on its own instance. Add an entry to `tasks`, keyed by the task's name:

```hcl
tasks = {
  db_migrate = {
    enabled_services = ["teak-myapp@db_migrate"]
  }
}
```

Each entry gets a launch template and an auto scaling group. The group is named `<name>-<task>-template` and is sized to zero, so nothing runs until something launches an instance from the template.

`enabled_services` are enabled and started when an instance boots. The module doesn't shut the instance down afterward, so it stays up until the service or whatever launched it does.

If any task lists a dropin, every entry in `tasks` needs at least one, even a plain file with no template vars (`"<path>" = {}`, read from `dropins/<path>` in your root module). Otherwise the plan fails with "attribute types must all match for conversion to map". `boot_scripts` follows the same rule, and those run at boot, so don't copy one you don't want run.

## Releasing

Merge to `main`, then push a commit to `main` with the subject `Promote to: vX.Y.Z`. CI tests it and, if green, tags it. No such subject, no tag.
