# Online Users for Redmine

**Online Users** shows active users, their last activity and the most recent 100 records. Summary counts and charts refresh every five seconds. Use **Refresh** to reload the tables.

## Access

In **Administration → Roles and permissions**, edit a role, select **View users dashboard** under **Project**, and save. This permission controls the top menu, `/online_users` and `/online_users/statistics`. Redmine administrators retain access, including **Administration → Online Users**.

- Redmine checks this permission globally. A grant through any applicable role unlocks the dashboard. Granting it to the Non member role can enable it for all signed-in users.
- The dashboard respects Redmine's user visibility settings. Only administrators see the login column, page paths, IP addresses, browser details and server metrics. Some server metrics require Linux `/proc` files and the `df` command.
- Version 1.1 uses `view_users_dashboard`. Review role grants after upgrading. The old `view_online_users` flag does not grant access.

## Installation and upgrades

Version 1.1 targets Redmine 6.1 and 7.0. From the Redmine application directory, clone the plugin for a new installation or update the existing checkout. Back up the database before migrating.

```sh
git clone https://github.com/KUWAITNET/redmine_online_users.git plugins/online_users
bundle exec rake redmine:plugins:migrate NAME=online_users RAILS_ENV=production
```

Restart Redmine. Existing installations with migration 001 recorded retain their data.

## Activity data

Every signed-in browser sends a heartbeat every 30 seconds, including users without dashboard access. A user counts as online for five minutes after the last heartbeat. The plugin keeps one record per user in `user_activity` with the last page path, IP address, user agent and timestamp. Opening the dashboard removes records older than 30 days.

New heartbeats omit URL queries and fragments. Version 1.1 also hides these parts of existing records when displaying them. Existing database values remain until overwritten or removed by cleanup.

## Tests

Run `test/run.sh 6.1` and `test/run.sh 7.0` with Kiri. Each run creates a disposable Redmine instance with a fresh SQLite database.
