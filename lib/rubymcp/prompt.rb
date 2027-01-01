# frozen_string_literal: true

module RubyMCP
  class Prompt < MCP::Prompt
    include Component

    NAME_SUFFIX = 'Prompt'

    def self.inherited(subclass)
      super
      subclass.title(self.title)
      subclass.description(self.description)
      subclass.arguments(self.arguments.deep_dup)
    end

    def self.param(name, required: false, description: nil)
      self.arguments(self.arguments.reject { |argument| argument.name == name.to_s } + [
        MCP::Prompt::Argument.new(name: name.to_s, required: required, description: description)
      ])
    end

    def self.template(arguments, server_context: {})
      arguments ||= {}
      declared_names = self.arguments.collect(&:name)
      unless arguments.all? { |name, value| declared_names.include?(name.to_s) && value.is_a?(String) }
        raise MCP::Server::RequestHandlerError.new('Prompt arguments must be declared strings', nil, error_code: -32_602)
      end

      self.response(self.new(context: server_context).call(**arguments.transform_keys(&:to_sym)))
    end

    def self.response(result)
      case result
      when MCP::Prompt::Result
        result
      when String
        message = MCP::Prompt::Message.new(role: 'user', content: { type: 'text', text: result })
        MCP::Prompt::Result.new(description: self.description, messages: [message])
      else
        MCP::Prompt::Result.new(description: self.description, messages: result)
      end
    end
  end
end
