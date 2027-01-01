# Troubleshooting

## Every request returns 401

`config.context` returned `nil`. That's the default, so check that you've set up [Devise](../guide/devise) or [custom authentication](../guide/custom-authentication) and restarted Rails.

With Devise, a `401` also means the token has expired or been revoked, was issued for a different address, or belongs to an account that's locked or deleted. Disconnect and reconnect the assistant to get a new one.

## 403 with "Invalid Host header"

Add your hostname to `config.allowed_hosts`, without `https://`:

```ruby
config.allowed_hosts = ['app.example.com']
```

If you see Rails' own "Blocked hosts" page instead, add it to `config.hosts` in the environment file.

## 403 with "Invalid Origin header"

Browser code on another site is calling `/mcp`. Add that site to `config.allowed_origins`, including `https://`.

## 403 with "Insufficient scope"

The token doesn't have the `mcp` scope. Reconnect the assistant.

## A tool is missing

- Is it in `app/tools`, and does the file name match the class?
- Does it call `abstract!`?
- Does `visible?` return `true` for the account you signed in with?
- Has the assistant refreshed its list? Some only do that when you reconnect.

## "Internal error calling tool"

Your tool raised an exception other than `Error`. RubyMCP passes it to [Rails' error reporter](https://guides.rubyonrails.org/error_reporting.html), so it appears in your error tracker if that subscribes to Rails errors.

Rails doesn't log reported errors by itself. To see them in your development log, add a subscriber:

```ruby
# config/initializers/error_logging.rb
class ErrorLogger
  def report(error, **)
    Rails.logger.error(error.full_message)
  end
end

Rails.error.subscribe(ErrorLogger.new) if Rails.env.development?
```

See [reporting a problem](../guide/tools#report-a-problem) for errors you want the assistant to see.

## Sign-in says the redirect URI is invalid

The address in `config/rubymcp_clients.yml` must match the assistant's callback exactly, including any trailing slash. Fix it and run `bin/rails rubymcp:clients:sync`.

## The Devise generator stops with an error

| Message | What to do |
| --- | --- |
| Requires doorkeeper ~> 6.0 | Update Doorkeeper. The 6.0 betas and release candidates aren't supported. |
| Doorkeeper is already configured | Connect your existing setup with [custom authentication](../guide/custom-authentication). |
| Requires integer account IDs | The same. The generated tables expect integer IDs. |
| Run rubymcp:install first | Run `bin/rails generate rubymcp:install`, then try again. |
