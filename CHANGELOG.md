# Changelog

RubyMCP follows [Semantic Versioning](https://semver.org). Before 1.0, minor versions can include breaking changes.

## 0.5.0 (unreleased)

The first version intended for RubyGems.

### Breaking changes

- Requires Ruby 3.3 and Rails 8.0 or newer. The Devise generator never worked on Rails 7.2.
- Requires version 1.16 or newer of the official `mcp` SDK, which is stricter about malformed requests and refuses calls with more than 25,000 array items and object keys.
- The Devise integration requires Doorkeeper 6.0. Betas and release candidates aren't supported.
- Removed prompts, resources and background tasks. RubyMCP now covers tools and sign-in.

### Added

- A documentation site at <https://jonathangrinstead.github.io/ruby_mcp/>.

### Changed

- The Devise generator's errors link to the custom authentication guide.

## 0.4.0

The initial version, available only from GitHub.
