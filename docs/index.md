---
layout: page
sidebar: false
title: Give AI assistants access to your Rails app
---

<div class="home">

<section class="home__intro">
<div>
<h1>Plug AI assistants into your Rails app</h1>
<p>Write a Ruby class. Claude and other MCP clients can call it, signed in as one of your users. RubyMCP handles the Rails side: finding your tools, checking arguments and signing people in.</p>
<div class="home__actions">
<a class="home__button" href="./guide/getting-started">Get started</a>
<a href="https://github.com/jonathangrinstead/ruby_mcp">View on GitHub</a>
</div>
</div>
<img class="home__mark home__mark--light" src="/logo.svg" alt="" width="320" height="320">
<img class="home__mark home__mark--dark" src="/logo-dark.svg" alt="" width="320" height="320">
</section>

<section class="home__exchange">
<div class="vp-doc">

```ruby
# app/tools/find_startup_tool.rb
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

</div>
<div class="home__chat">
<p class="home__message home__message--person">What's the website for Acme?</p>
<p class="home__call">find_startup(name: "Acme")</p>
<p class="home__message">Acme's website is acme.example.</p>
</div>
</section>

<section class="home__split">
<div>
<h2>It's just your Rails app</h2>
<p>Tools live in <code>app/tools</code> and use the models you already have. The official <a href="https://github.com/modelcontextprotocol/ruby-sdk">MCP Ruby SDK</a> looks after the protocol.</p>
</div>
<dl>
<dt>Nothing to register</dt>
<dd>Add a class and it's available. Edit it in development and it reloads.</dd>
<dt>Real users, real permissions</dt>
<dd>People sign in through Devise and approve access. Every tool gets <code>current_account</code>, and you choose who can see what.</dd>
<dt>Closed by default</dt>
<dd>A new install rejects every request until you set up authentication.</dd>
</dl>
</section>

</div>
