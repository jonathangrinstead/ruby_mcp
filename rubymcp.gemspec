# frozen_string_literal: true

require_relative 'lib/rubymcp/version'

Gem::Specification.new do |spec|
  spec.name = 'rubymcp'
  spec.version = RubyMCP::VERSION
  spec.authors = ['Jonathan Grinstead']
  spec.summary = 'Give AI assistants access to your Rails app with plain Ruby classes'
  spec.description = 'Build MCP servers in Rails. Write tools as Ruby classes, choose who can see them, and let people ' \
    'sign in from assistants such as Claude with their existing Devise account. Built on the official MCP SDK.'
  spec.homepage = 'https://jonathangrinstead.github.io/ruby_mcp/'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3'
  spec.files = Dir['lib/**/*', 'README.md', 'CHANGELOG.md', 'LICENSE']
  spec.require_paths = ['lib']
  spec.metadata = {
    'homepage_uri' => spec.homepage,
    'documentation_uri' => "#{spec.homepage}guide/getting-started",
    'source_code_uri' => 'https://github.com/jonathangrinstead/ruby_mcp',
    'changelog_uri' => 'https://github.com/jonathangrinstead/ruby_mcp/blob/main/CHANGELOG.md',
    'bug_tracker_uri' => 'https://github.com/jonathangrinstead/ruby_mcp/issues',
    'rubygems_mfa_required' => 'true'
  }

  spec.add_dependency 'mcp', '~> 1.16'
  spec.add_dependency 'railties', '>= 8.0', '< 9'
end
