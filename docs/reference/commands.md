# Commands

## Generators

| Command | What it does |
| --- | --- |
| `bin/rails generate rubymcp:install` | Adds the initializer, `ApplicationTool` and the `/mcp` route. |
| `bin/rails generate rubymcp:tool find_startup` | Creates `app/tools/find_startup_tool.rb`. Use `admin/find_startup` for a namespace. |
| `bin/rails generate rubymcp:devise Account --issuer=https://app.example.com` | Sets up [sign-in with Devise](../guide/devise). |
| `bin/rails generate rubymcp:clients` | Creates an empty `config/rubymcp_clients.yml`. The Devise generator does this for you. |

## Rake tasks

| Command | What it does |
| --- | --- |
| `bin/rails rubymcp:clients:sync` | Saves `config/rubymcp_clients.yml` to the database and prints each client ID. If any entry is invalid, nothing changes. |
| `bin/rails rubymcp:register_client NAME=Claude REDIRECT_URI=https://claude.ai/api/mcp/auth_callback` | Registers one client without using the file. Added by the Devise generator. |

## Routes

| Route | Added by | Purpose |
| --- | --- | --- |
| `/mcp` | `rubymcp:install` | The address assistants connect to |
| `/.well-known/oauth-protected-resource/mcp` | `rubymcp:devise` | Tells assistants how to sign in |
| `/.well-known/oauth-authorization-server` | `rubymcp:devise` | Describes your sign-in server |
| `/oauth/*` | `rubymcp:devise` | Doorkeeper's consent and token pages |
