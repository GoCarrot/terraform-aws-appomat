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

Each entry gets a launch template and an auto scaling group named `<name>-<task>-template`. The group is sized to zero, so nothing runs until something launches an instance from the template.

`dropins` and `boot_scripts` must have the same value shape in every entry of `tasks`. If one task passes template vars to a dropin, every other task needs a dropin with those vars too. Leaving `dropins` out, or setting `{}`, fails with "attribute types must all match for conversion to map".

## Releasing

Merge to `main`, then push a commit to `main` with the subject `Promote to: vX.Y.Z`. CI tests it and, if green, tags it. No such subject, no tag.
