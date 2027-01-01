# Permissions

There are two questions to answer: who can see a tool, and which records it can touch. You need to answer both.

## Choose who sees a tool

Define `visible?` on the class:

```ruby
class CloseRoundTool < ApplicationTool
  description 'Close a funding round'

  def self.visible?(context:)
    context.fetch(:current_account).admin?
  end

  def call
    { closed: true }
  end
end
```

If it returns `false`, the tool is left out of the list and can't be called by name either. The check runs on every request, so a change to someone's role applies straight away.

Keep it quick. RubyMCP runs it for every tool on each request, so avoid a database query here.

To apply a rule to a group of tools, define `visible?` on a shared parent class.

## Limit which records a tool can use

Start every query from `current_account`:

```ruby
# Only finds this account's startups
self.current_account.startups.find_by(name: name)

# Finds anyone's startups
Startup.find_by(name: name)
```

Arguments come from the assistant, so treat them like any other user input. An ID that appears in a conversation doesn't prove that this person may use it.

If you already use Pundit, call your policy in the tool:

```ruby
def call(name:)
  startup = self.startup!(name)
  raise Error, "You can't edit this startup" unless StartupPolicy.new(self.current_account, startup).update?

  startup.touch
  { name: startup.name }
end
```

## Use the rest of the context

`current_account` reads from the hash returned by your `context` setting. Anything else you put in that hash is available through `self.context`:

```ruby
self.context.fetch(:organisation)
```
