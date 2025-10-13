#!/usr/bin/env ruby
# frozen_string_literal: true

# Basic MCP Integration Test for Rails
require_relative 'config/environment'
require 'test/unit'
require 'net/http'
require 'json'
require 'uri'

class BasicMCPIntegrationTest < Test::Unit::TestCase
  def setup
    Rails.env = 'test'

    # Clean up any existing data
    Project.destroy_all if defined?(Project)

    # Create test projects
    Project.create!(
      name: 'E-commerce Platform',
      description: 'A modern e-commerce platform',
      git_remote: 'https://github.com/company/ecommerce'
    ) if defined?(Project)

    Project.create!(
      name: 'Blog System',
      description: 'Simple blog system',
      git_remote: 'https://github.com/company/blog'
    ) if defined?(Project)
  end

  def test_mcp_server_info
    puts "\n=== Testing MCP Server Info ==="

    response = make_http_request('GET', '/mcp')

    assert_equal '200', response.code

    data = JSON.parse(response.body)
    assert_equal 'LLM BDD System', data['name']
    assert_equal '1.0.0', data['version']
    assert_equal 'active', data['mcp_status']

    puts "✅ Server info test passed"
  end

  def test_mcp_tools_list
    puts "\n=== Testing MCP Tools List ==="

    request_body = {
      jsonrpc: "2.0",
      id: 1,
      method: "tools/list"
    }.to_json

    response = make_http_request('POST', '/mcp', request_body)

    assert_equal '200', response.code

    data = JSON.parse(response.body)
    assert_equal "2.0", data['jsonrpc']
    assert_equal 1, data['id']
    assert data['result']
    assert data['result']['tools']

    tools = data['result']['tools']
    assert tools.length > 0

    echo_tool = tools.find { |tool| tool['name'] == 'echo' }
    assert_not_nil echo_tool
    assert_equal 'Echo back the input message', echo_tool['description']

    puts "✅ Tools list test passed - found #{tools.length} tools"
  end

  def test_mcp_echo_tool
    puts "\n=== Testing MCP Echo Tool ==="

    request_body = {
      jsonrpc: "2.0",
      id: 2,
      method: "tools/call",
      params: {
        name: "echo",
        arguments: {
          message: "Hello from test!"
        }
      }
    }.to_json

    response = make_http_request('POST', '/mcp', request_body)

    assert_equal '200', response.code

    data = JSON.parse(response.body)
    assert_equal "2.0", data['jsonrpc']
    assert_equal 2, data['id']
    assert data['result']

    result = data['result']
    assert result['content']
    assert_equal false, result['isError']

    content = result['content']
    assert content.is_a?(Array)

    text_item = content.find { |item| item['type'] == 'text' }
    assert_not_nil text_item
    assert_equal 'Echo: Hello from test!', text_item['text']

    puts "✅ Echo tool test passed"
  end

  def test_invalid_tool
    puts "\n=== Testing Invalid Tool Handling ==="

    request_body = {
      jsonrpc: "2.0",
      id: 3,
      method: "tools/call",
      params: {
        name: "nonexistent_tool",
        arguments: {}
      }
    }.to_json

    response = make_http_request('POST', '/mcp', request_body)

    # Should return error response, not 500
    data = JSON.parse(response.body)
    assert data['error'], "Should return JSON-RPC error for invalid tool"

    puts "✅ Invalid tool test passed"
  end

  private

  def make_http_request(method, path, body = nil)
    uri = URI("http://127.0.0.1:#{server_port}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.read_timeout = 10

    case method.upcase
    when 'GET'
      http.get(uri.path)
    when 'POST'
      request = Net::HTTP::Post.new(uri.path)
      request['Content-Type'] = 'application/json'
      request.body = body if body
      http.request(request)
    end
  end

  def server_port
    @server_port ||= begin
      # Use a different approach than Capybara
      require 'socket'

      # Find an available port
      socket = Socket.new(:INET, :STREAM, 0)
      socket.bind(Addrinfo.tcp("127.0.0.1", 0))
      port = socket.local_address.ip_port
      socket.close

      # Start Rails server on this port in background
      start_test_server(port)

      port
    end
  end

  def start_test_server(port)
    return if @server_started

    # Start server in background thread
    @server_thread = Thread.new do
      # Use Rack directly instead of full Rails server
      require 'rack'
      require 'webrick'

      app = Rails.application
      server = WEBrick::HTTPServer.new(
        Port: port,
        Host: '127.0.0.1',
        AccessLog: [],
        Logger: WEBrick::Log.new(File.open(File::NULL, 'w'))
      )

      server.mount '/', Rack::Handler::WEBrick, app

      trap('INT') { server.shutdown }
      server.start
    end

    # Give server time to start
    sleep 1
    @server_started = true

    # Register cleanup
    at_exit { cleanup_server }
  end

  def cleanup_server
    if @server_thread
      @server_thread.kill
      @server_thread.join(1)
    end
  end
end

if __FILE__ == $0
  puts "Running Basic MCP Integration Tests"
  puts "=" * 50

  # Run the tests
  exit Test::Unit::AutoRunner.run
end
