# Connect an assistant

Any MCP client that supports Streamable HTTP can connect to `https://app.example.com/mcp`. Your app needs to be reachable from the internet over HTTPS.

## Claude on the web, desktop or mobile

First, set up [sign-in with Devise](./devise) and register Claude's callback, `https://claude.ai/api/mcp/auth_callback`. Then, in Claude:

1. Open the connector settings and add a custom connector.
2. Enter your address, `https://app.example.com/mcp`.
3. Open the advanced settings and paste the client ID from `rubymcp:clients:sync`. Leave the client secret empty.
4. Connect, sign in to your app and approve access.

Ask Claude something that needs one of your tools. Anthropic's [connector guide](https://claude.com/docs/connectors/custom/add-unlisted) has the current steps if the screens have changed.

## Claude Code

Claude Code can connect with a fixed token if you use [custom authentication](./custom-authentication#will-it-work-with-my-assistant). It can't use the Devise sign-in yet, because its callback is a local address and RubyMCP only accepts HTTPS callbacks.

## Other assistants

Find the client's callback address, add it to `config/rubymcp_clients.yml` under a new key and run `bin/rails rubymcp:clients:sync`. The client must let you enter a client ID yourself, because RubyMCP doesn't support automatic registration.

## Try it from your own machine

A tunnel such as [ngrok](https://ngrok.com) gives your development server a public HTTPS address. Use the same address in three places:

1. **The Devise generator**, as `--issuer`. If you've already run it, [change the address](./devise#change-your-public-address).
2. **Rails**, with `config.hosts << 'your-address.ngrok.app'` in `config/environments/development.rb`.
3. **The assistant**, followed by `/mcp`.

A fixed address saves you from changing all three each time. Make sure you've removed the development-only `config.context` line from the getting started guide first, or anyone with the address will be signed in.
