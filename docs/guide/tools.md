# Tools

A tool is a Ruby class with a description, some parameters and a `call` method.

## Name your tool

The name comes from the class:

| Class | File | Tool name |
| --- | --- | --- |
| `FindStartupTool` | `app/tools/find_startup_tool.rb` | `find_startup` |
| `Admin::EchoTool` | `app/tools/admin/echo_tool.rb` | `admin_echo` |

Set `tool_name 'something_else'` if you want a different one. Renaming a class changes its tool name, so assistants will see it as a new tool.

## Describe it

The description is how the assistant decides whether to use your tool. Say what it does and when it helps:

```ruby
description 'Find a startup by its exact name. Use list_startups if unsure.'
```

## Add parameters

```ruby
class ListStartupsTool < ApplicationTool
  description 'List your startups, newest first'
  param :stage, type: :string, enum: ['seed', 'series_a'], description: 'Only include this funding stage'
  param :limit, type: :integer, minimum: 1, maximum: 50, description: 'How many to return'

  def call(stage: nil, limit: 10)
    startups = self.current_account.startups.order(created_at: :desc).limit(limit)
    startups = startups.where(stage: stage) if stage

    { startups: startups.collect { |startup| { name: startup.name, stage: startup.stage } } }
  end
end
```

- `type` is a [JSON Schema type](https://json-schema.org/understanding-json-schema/reference/type): `:string`, `:integer`, `:number`, `:boolean`, `:array` or `:object`.
- Parameters are optional unless you add `required: true`. Give optional ones a default in `call`.
- Any other option, such as `description`, `enum` or `minimum`, is added to the schema as it is.

For a list, describe its items:

```ruby
param :names, type: :array, items: { type: 'string' }, required: true
```

Missing, mistyped and undeclared arguments are rejected before `call` runs. The assistant sees what was wrong and can try again.

A `pattern` follows JavaScript's rules, so `^` and `$` match the start and end of the whole value, not of each line.

A call can contain up to 25,000 array items and object keys in total. If a tool needs more, raise the SDK's limit in `config/initializers/rubymcp.rb`:

```ruby
MCP.configure { |config| config.max_tool_call_argument_elements = 100_000 }
```

## Return a result

| You return | The assistant receives |
| --- | --- |
| A hash | The data as structured content, and as JSON text |
| A string | Plain text |
| An `MCP::Tool::Response` | Exactly what you built |

Return only what the assistant needs. Passing a whole record to the assistant can expose columns you didn't mean to share.

Arrays, numbers, booleans and `nil` are also converted, but a hash with named keys is easier for an assistant to understand.

## Report a problem

Raise `Error` when the assistant or the user can do something about it:

```ruby
raise Error, "No startup called #{name}" unless startup
```

The assistant receives your message. Any other exception is sent to [Rails' error reporter](https://guides.rubyonrails.org/error_reporting.html), and the assistant gets a generic internal error, so database messages and other details stay private.

That includes `ActiveRecord::RecordNotFound`. Use `find_by` and raise `Error` if you want the assistant to know that nothing matched.

## Tell assistants what to expect

Annotations describe how a tool behaves. Some clients use them when deciding whether to ask the user first:

```ruby
annotations(read_only_hint: true, open_world_hint: false)
```

You can also set `destructive_hint` and `idempotent_hint`. These are hints and don't enforce anything.

To describe the shape of the result, add an output schema. If a result doesn't match, the assistant gets an internal error instead:

```ruby
output_schema(
  properties: { name: { type: 'string' }, website: { type: 'string' } },
  required: ['name', 'website']
)
```

## Share behaviour

Put common code in `ApplicationTool`. `abstract!` stops it being offered as a tool itself:

```ruby
class ApplicationTool < RubyMCP::Tool
  abstract!

  private

  def startup!(name)
    self.current_account.startups.find_by(name: name) || raise(Error, "No startup called #{name}")
  end
end
```

Child tools inherit their parent's description, parameters, annotations and output schema. They don't inherit `abstract!`.
