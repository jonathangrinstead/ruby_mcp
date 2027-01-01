# Getting started

Install RubyMCP, write a tool and call it on your own machine. It takes about five minutes.

You need Ruby 3.2 or newer and a Rails app on 7.2 to 8.x.

## Install the gem

RubyMCP isn't on RubyGems yet, so add it from GitHub:

```sh
bundle add rubymcp --github jonathangrinstead/ruby_mcp --branch main
bin/rails generate rubymcp:install
```

The generator adds three things:

- `app/tools/application_tool.rb`, the parent class for your tools
- `config/initializers/rubymcp.rb`, your settings
- a `/mcp` route, which is the address assistants connect to

## Write a tool

```sh
bin/rails generate rubymcp:tool find_startup
```

Open `app/tools/find_startup_tool.rb` and make it do something useful. This example assumes an `Account` model that has many startups:

```ruby
class FindStartupTool < ApplicationTool
  description 'Find a startup by name'
  param :name, type: :string, required: true

  def call(name:)
    startup = self.current_account.startups.find_by(name: name)
    raise Error, "No startup called #{name}" unless startup

    { name: startup.name, website: startup.website }
  end
end
```

The assistant reads the description to decide when to use the tool. RubyMCP checks the arguments before `call` runs, and turns whatever you return into a response.

## Let yourself in

RubyMCP rejects every request until you tell it who is calling. While you try things out, use the first account in your development database:

```ruby
# config/initializers/rubymcp.rb
RubyMCP.configure do |config|
  config.name = 'my_app'
  config.allowed_hosts = []
  config.context = ->(_request) { { current_account: Account.first } if Rails.env.development? }
end
```

::: warning
Anyone who can reach your development server is now signed in as that account. Replace this with real authentication before you share the server through a tunnel or deploy it.
:::

## Call it

Restart Rails, then ask for the list of tools:

```sh
curl http://localhost:3000/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}'
```

And call yours:

```sh
curl http://localhost:3000/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "find_startup", "arguments": {"name": "Acme"}}}'
```

If you'd rather click around, the official [MCP Inspector](https://github.com/modelcontextprotocol/inspector) gives you a page for listing and calling tools. Choose **Streamable HTTP** and enter `http://localhost:3000/mcp`:

```sh
npx @modelcontextprotocol/inspector
```

## Next steps

1. Learn what else [tools](./tools) can do.
2. Set up [sign-in with Devise](./devise) so each person uses their own account.
3. [Connect an assistant](./connect-an-assistant) such as Claude.
