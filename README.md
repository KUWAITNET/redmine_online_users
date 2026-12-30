# Online Users for Redmine

Redmine administrators can see who is online, review the last activity of up to 100 users, and monitor CPU load, memory and disk usage at `/online_users`. The dashboard polls server metrics every five seconds. Several metrics depend on Linux `/proc` files and the `df` command.

## Installation

From the Redmine application directory, clone the plugin into `plugins/online_users`. Redmine uses the directory name to locate plugin assets.

```sh
git clone https://github.com/KUWAITNET/redmine_online_users.git plugins/online_users
bundle exec rake redmine:plugins:migrate NAME=online_users RAILS_ENV=production
```

Restart Redmine, sign in as an administrator and open **Administration → Online Users**. The plugin uses root-relative URLs, so check the heartbeat endpoint if you host Redmine under a subpath.

## Activity data

Signed-in browsers send a heartbeat every 30 seconds. A user counts as online for five minutes after the last heartbeat. The plugin keeps one record per user in `user_activity`, including the last page path and query string, IP address, user agent and timestamp. Opening the dashboard removes records older than 30 days.

Review these fields before enabling the plugin on an instance where URLs can contain sensitive data.
