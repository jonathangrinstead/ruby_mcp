# Configuration

Settings live in `config/initializers/rubymcp.rb`:

```ruby
RubyMCP.configure do |config|
  config.name = 'my_app'
  config.version = '1.0.0'
  config.instructions = 'Use these tools to look up startups and funding rounds.'
  config.allowed_hosts = ['app.example.com']
  config.allowed_origins = []
  config.context = ->(_request) { nil }
end
```

Restart Rails after changing them.

| Setting | Default | What it does |
| --- | --- | --- |
| `name` | `'rails_app'` | The server name shown to assistants. The generator uses your app's name. |
| `version` | `'1.0.0'` | The server version shown to assistants. |
| `instructions` | `nil` | General advice for the assistant about your tools. |
| `allowed_hosts` | `[]` | Public hostnames that can serve `/mcp`. Localhost always works. |
| `allowed_origins` | `[]` | Other websites whose browser code may call `/mcp`, such as `'https://chat.example.com'`. |
| `context` | Refuses everyone | Identifies the caller. See [custom authentication](../guide/custom-authentication). |

The Devise generator adds `config/initializers/rubymcp_devise.rb`, which sets `context` and adds your hostname to `allowed_hosts`. It loads after `rubymcp.rb`, so its `context` wins.

## Client file

`config/rubymcp_clients.yml` lists the assistants that can sign people in:

```yaml
claude:
  name: Claude
  redirect_uris:
    - https://claude.ai/api/mcp/auth_callback
```

| Setting | Required | What it does |
| --- | --- | --- |
| The key | Yes | Lowercase letters, numbers, `_` and `-`, starting with a letter. Becomes the client ID `rubymcp_claude`. |
| `name` | Yes | Shown on the consent screen. |
| `redirect_uris` | Yes | Exact HTTPS callback addresses. |
| `client_id` | No | Takes over a client that's already in your database. |
