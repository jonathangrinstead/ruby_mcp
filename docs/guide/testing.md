# Testing

## Test a tool on its own

Call the class with a context and its arguments:

```ruby
RSpec.describe FindStartupTool do
  it 'finds a startup and explains when nothing matches' do
    account = Account.create!(email: 'ada@example.com', password: 'a-long-test-password')
    account.startups.create!(name: 'Acme', website: 'https://acme.example')

    response = FindStartupTool.call(server_context: { current_account: account }, name: 'Acme')
    expect(response.structured_content).to eq(name: 'Acme', website: 'https://acme.example')

    response = FindStartupTool.call(server_context: { current_account: account }, name: 'Missing')
    expect(response.error?).to eq(true)
    expect(response.content.first[:text]).to eq('No startup called Missing')
  end
end
```

This skips argument checks and `visible?`, which happen in the endpoint.

## Test the endpoint

A request spec covers authentication, visibility and argument checks too. Set the context yourself so you don't need a real token:

```ruby
RSpec.describe 'MCP', type: :request do
  before do
    @account = Account.create!(email: 'ada@example.com', password: 'a-long-test-password')
    allow(RubyMCP.configuration).to receive(:context).and_return(->(_request) { { current_account: @account } })
    allow(RubyMCP.configuration).to receive(:allowed_hosts).and_return(['www.example.com'])
  end

  it 'rejects a call with no name' do
    post '/mcp',
      params: { jsonrpc: '2.0', id: 1, method: 'tools/call', params: { name: 'find_startup', arguments: {} } },
      headers: { 'Accept' => 'application/json, text/event-stream' },
      as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.dig('result', 'isError')).to eq(true)
  end
end
```

Problems inside a tool still return `200`. Look at `isError` in the result, not the status code.
