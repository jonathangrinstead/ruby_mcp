# Custom authentication

If you don't use Devise, tell RubyMCP how to work out who is calling. Set `config.context` to anything that responds to `call` and takes a [Rack request](https://rack.github.io/rack/main/Rack/Request.html).

Return a hash to let the request in, or `nil` to refuse it:

```ruby
# config/initializers/rubymcp.rb
RubyMCP.configure do |config|
  config.name = 'my_app'
  config.allowed_hosts = ['app.example.com']
  config.context = lambda do |request|
    token = request.get_header('HTTP_AUTHORIZATION').to_s.delete_prefix('Bearer ')
    account = ApiToken.active.find_by(digest: Digest::SHA256.hexdigest(token))&.account

    { current_account: account } if account
  end
end
```

`ApiToken` stands for however your app stores tokens. Store a digest, never the token itself.

- Include `current_account` if your tools use it. Add anything else they need, such as an organisation.
- Returning `nil` or `false` sends a `401`. Any other value that isn't a hash raises an error.
- This runs before anything else, on every request.

## Will it work with my assistant?

Fixed tokens suit clients that let you set a header. Claude Code, for example:

```sh
claude mcp add --transport http my-app https://app.example.com/mcp \
  --header "Authorization: Bearer YOUR_TOKEN"
```

Assistants such as Claude on the web sign people in with OAuth. For those, use the [Devise setup](./devise) or provide your own OAuth server.

If you do that, raise `RubyMCP::AuthenticationError` so the assistant knows where to start:

```ruby
raise RubyMCP::AuthenticationError.new(
  status: :unauthorized,
  challenge: 'Bearer resource_metadata="https://app.example.com/.well-known/oauth-protected-resource/mcp"'
)
```
