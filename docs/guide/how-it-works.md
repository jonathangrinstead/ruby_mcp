# How it works

[MCP](https://modelcontextprotocol.io) is an open standard that lets AI assistants use other software. Your app publishes a list of tools. The assistant picks one, sends the arguments and reads the result.

RubyMCP is the layer between that standard and your Rails app.

## Who does what

| Part | Looks after |
| --- | --- |
| Your app | Tools, models and permission checks |
| RubyMCP | Finding tools, identifying the caller, sign-in and Rails generators |
| [MCP Ruby SDK](https://github.com/modelcontextprotocol/ruby-sdk) | The protocol, argument checking and HTTP transport |
| Devise and Doorkeeper | Accounts, consent and access tokens, if you use them |

## What happens in a request

Say someone asks Claude for Acme's website:

1. Claude sends a `tools/call` request to `/mcp` with an access token.
2. RubyMCP passes the request to your `context` setting, which works out who is calling. No answer means a `401` response, and nothing else runs.
3. RubyMCP collects the tools that person is allowed to see.
4. The SDK finds `find_startup` and checks the arguments against its `param` declarations.
5. RubyMCP creates a new `FindStartupTool` and runs `call`.
6. The return value goes back to Claude, which uses it to answer.

Every request gets a new tool instance and a new list of tools. Nothing is kept between requests, so you can run as many web processes as you like.

## It doesn't go through your controllers

`/mcp` is mounted directly in your routes. Your `ApplicationController` callbacks don't run, so a `before_action` that checks a subscription or sets the current tenant won't apply. Do that work in your [authentication](./custom-authentication) or in `ApplicationTool`.

## How tools are found

RubyMCP loads everything in `app/tools` when Rails boots and again after each code reload. Any named class that inherits from `RubyMCP::Tool` is available, unless it calls `abstract!` or hides itself with [`visible?`](./permissions).

## What isn't included

RubyMCP covers tools. It doesn't support MCP resources or prompts, streamed responses, or clients that register themselves automatically.
