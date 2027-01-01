<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/public/logotype-dark.svg">
  <img src="docs/public/logotype.svg" alt="RubyMCP" height="110">
</picture>

<strong>Plug AI assistants into your Rails app</strong>

<p>Write a Ruby class. Claude and other MCP clients can call it, signed in as one of your users.</p>

[Getting started](docs/guide/getting-started.md) · [Tools](docs/guide/tools.md) · [Sign-in with Devise](docs/guide/devise.md) · [Connect an assistant](docs/guide/connect-an-assistant.md)

</div>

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

Now ask Claude, "What's the website for Acme?"

> [!NOTE]
> RubyMCP is an early release and isn't on RubyGems yet. Install it from GitHub for now.

---

## Why RubyMCP?

[MCP](https://modelcontextprotocol.io) is the open standard AI assistants use to work with other software. The official [Ruby SDK](https://github.com/modelcontextprotocol/ruby-sdk) speaks the protocol, but a Rails app needs more than that: somewhere to put tools, a way to know who is calling, and a sign-in flow that assistants understand.

RubyMCP adds those pieces. Your tools are ordinary Ruby classes that use the models you already have.

## Which gem should I use?

RubyMCP is for Rails apps whose users need to sign in from an assistant. It gives you tool classes, an OAuth server and a consent screen, built on Devise, Doorkeeper and the official SDK. If you need something else, one of these may suit you better:

| You want to | Use |
| --- | --- |
| Let people connect Claude to your Rails app with their Devise login | **RubyMCP** |
| Turn your existing controllers into tools | [mcp_on_ruby](https://github.com/nagstler/mcp_on_ruby) |
| Offer prompts, resources and sessions from a Rails 8.1 app | [ActionMCP](https://github.com/seuros/action_mcp) |
| Build a server with Sinatra or plain Rack | [fast-mcp](https://github.com/yjacquin/fast-mcp) |
| Work with the protocol directly | [mcp](https://github.com/modelcontextprotocol/ruby-sdk), the official SDK |
| **Use** other people's MCP servers from your app | [ruby_llm-mcp](https://github.com/patvice/ruby_llm-mcp) or [ruby-mcp-client](https://github.com/simonx1/ruby-mcp-client) |

Already have a Rails MCP server and only need sign-in? Look at [mcp-auth](https://github.com/SerhiiBorozenets/mcp-auth).

## Show me the code

```ruby
# Take arguments, checked before your code runs
param :stage, type: :string, enum: ['seed', 'series_a']
param :limit, type: :integer, minimum: 1, maximum: 50
```

```ruby
# Return a hash or a string
{ name: startup.name, website: startup.website }
```

```ruby
# Explain what went wrong. Other exceptions stay private.
raise Error, 'That funding round is already closed'
```

```ruby
# Work as the person who signed in
self.current_account.startups.find_by(name: name)
```

```ruby
# Choose who can see a tool
def self.visible?(context:)
  context.fetch(:current_account).admin?
end
```

```ruby
# Tell the assistant a tool only reads data
annotations(read_only_hint: true)
```

## Get started

You need Ruby 3.2+ and Rails 7.2 to 8.x.

```sh
bundle add rubymcp --github jonathangrinstead/ruby_mcp --branch main
bin/rails generate rubymcp:install
bin/rails generate rubymcp:tool find_startup
```

Fill in `app/tools/find_startup_tool.rb` and restart Rails. Assistants connect to `/mcp`.

**Every request is refused until you set up authentication.** The [getting started guide](docs/guide/getting-started.md) shows how to let yourself in on your own machine and call your first tool.

## Let people sign in

Already using Devise? Generate the whole OAuth flow, built on [Doorkeeper](https://github.com/doorkeeper-gem/doorkeeper):

```sh
bundle add doorkeeper --version '~> 6.0'
bin/rails generate rubymcp:devise Account --issuer=https://app.example.com
bin/rails db:migrate
```

List the assistants you want to allow in `config/rubymcp_clients.yml`:

```yaml
claude:
  name: Claude
  redirect_uris:
    - https://claude.ai/api/mcp/auth_callback
```

```sh
bin/rails rubymcp:clients:sync
```

Restart Rails, then add `https://app.example.com/mcp` to Claude as a custom connector with the client ID that was printed. People sign in with their existing account and approve access.

The [Devise guide](docs/guide/devise.md) covers what your app needs first. Not using Devise? [Bring your own authentication](docs/guide/custom-authentication.md).

## How it works

```mermaid
flowchart LR
  assistant[AI assistant] -->|calls a tool| endpoint["/mcp"]
  endpoint --> caller[Who is calling?]
  caller --> allowed[What can they see?]
  allowed --> tool[Your tool]
  tool -->|result| assistant
```

RubyMCP works out who is calling, offers only the tools they can see, checks the arguments and runs your class. The SDK handles the protocol in between. `/mcp` doesn't pass through your controllers, so their callbacks don't run.

Deciding who can see a tool doesn't limit which records it can touch. Start your queries from `current_account`, as above. [More on permissions](docs/guide/permissions.md).

## What's included

- **Tools** found automatically in `app/tools`, with code reloading in development
- **Argument checks** from your `param` declarations
- **Sign-in** through Devise and Doorkeeper, or your own authentication
- **Visibility rules** for each tool and account
- **Generators** for installation, tools and sign-in

RubyMCP doesn't support MCP resources or prompts, streamed responses, or automatic client registration.

## Documentation

**Guides:** [Getting started](docs/guide/getting-started.md) · [How it works](docs/guide/how-it-works.md) · [Tools](docs/guide/tools.md) · [Permissions](docs/guide/permissions.md) · [Testing](docs/guide/testing.md) · [Devise](docs/guide/devise.md) · [Custom authentication](docs/guide/custom-authentication.md) · [Connect an assistant](docs/guide/connect-an-assistant.md)

**Reference:** [Configuration](docs/reference/configuration.md) · [Commands](docs/reference/commands.md) · [Troubleshooting](docs/reference/troubleshooting.md)

## Contributing

Issues and pull requests are welcome. Run the checks before you open one:

```sh
bundle install
bundle exec rspec
bundle exec rubocop
```

To work on the documentation site:

```sh
cd docs
npm install
npm run dev
```

## License

Released under the [MIT License](LICENSE).
