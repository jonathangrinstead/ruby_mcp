# Sign-in with Devise

If your app uses Devise, RubyMCP can set up the whole sign-in process. People log in with their existing account, approve access, and the assistant gets a token that works only for your MCP endpoint.

[Doorkeeper](https://github.com/doorkeeper-gem/doorkeeper) issues the tokens.

## Before you start

You need:

- RubyMCP [installed](./getting-started)
- a full Rails app, not API-only, with a Devise sign-in page
- a Devise model with integer IDs
- no existing Doorkeeper setup

If that isn't your app, use [custom authentication](./custom-authentication).

## Set it up

```sh
bundle add doorkeeper --version '~> 6.0'
bin/rails generate rubymcp:devise Account --issuer=https://app.example.com
bin/rails db:migrate
```

Use the name of your own Devise model, such as `User`. `--issuer` is your app's public address, with no path. It must use HTTPS, except on localhost.

Restart Rails afterwards. If you followed the getting started guide, delete the development `config.context` line now. The new initializer replaces it.

::: tip It's always `current_account`
Your signed-in user is available as `current_account` in tools, whatever your model is called.
:::

## Register an assistant

Each assistant needs an entry in `config/rubymcp_clients.yml`, with the exact callback address it gives you:

```yaml
claude:
  name: Claude
  redirect_uris:
    - https://claude.ai/api/mcp/auth_callback
```

Then save it to your database:

```sh
bin/rails rubymcp:clients:sync
```

This prints a client ID, here `rubymcp_claude`. Run it in each environment, and again whenever you change the file.

- **Keep the key the same.** The client ID comes from it, so renaming `claude` creates a new client.
- **Removing an entry doesn't remove the client.** Delete its `Doorkeeper::Application` record to cut off access.
- **Callbacks must be exact HTTPS addresses**, with no wildcards.

Now you can [connect the assistant](./connect-an-assistant).

## What you get

- Sign-in uses the OAuth authorisation code flow with PKCE, so there's no client secret to look after.
- Access tokens last an hour and refresh automatically.
- Tokens are hashed in your database and tied to your `/mcp` address.
- Locked, deleted and otherwise inactive accounts are refused on their next request.

To change these, edit `config/initializers/doorkeeper.rb`. To change the wording on the consent screen, edit `config/locales/rubymcp.en.yml`.

## Change your public address

The address is written into `config/initializers/doorkeeper.rb` (twice) and `config/initializers/rubymcp_devise.rb` (twice). Update all four and restart. Existing tokens are tied to the old address, so people will need to sign in again.
