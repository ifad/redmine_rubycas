# Redmine RubyCAS

CAS authentication for Redmine using the RubyCAS client.

## Install

1. Install the plugin in `plugins/redmine_rubycas`.
2. Run `bundle install` from the Redmine root and restart Redmine.
3. Open **Administration > Plugins > Redmine RubyCAS > Configure**.
4. Set the CAS base URL for your server and enable the plugin.

## Compatibility and testing

The plugin uses Redmine's Zeitwerk loader. The Rails 7 target is Redmine 6.
Run these checks from the Redmine root with a test database configured.

```sh
RAILS_ENV=test bundle exec rake zeitwerk:check
RAILS_ENV=test bundle exec rake redmine:plugins:test NAME=redmine_rubycas
```

## License

The Redmine RubyCas Plugin is licensed under the MIT License (LICENSE.txt).

Copyright (c) 2013 Brandon Aaron

