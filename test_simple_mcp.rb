#!/usr/bin/env ruby
# frozen_string_literal: true

# Simple MCP Echo Test
require_relative 'config/environment'
require 'net/http'
require 'json'
require 'uri'

puts "=" * 40
puts "Simple MCP Echo Test"
puts "=" * 40

# Start a test server on a specific port
require 'puma'
require 'rack'

app = Rails.application
server = Puma::Server.new(app)
server.add_tcp_listener("127.0.0.1", 9292)

puts "\n1. Starting test server on port 9292..."
server_thread = Thread.new { server.run }
sleep 2 # Give server time to start

begin
  puts "\n2. Testing basic connectivity..."
  uri = URI("http://127.0.0.1:9292/mcp")
  http = Net::HTTP.new(uri.host, uri.port)
  http.read_timeout = 5

  # Test GET request
  get_response = http.get(uri.path)
  puts "✅ GET /mcp: #{get_response.code}"

  puts "\n3. Testing tools/list..."
  tools_request = {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/list"
  }.to_json

  post_request = Net::HTTP::Post.new(uri.path)
  post_request['Content-Type'] = 'application/json'
  post_request.body = tools_request

  tools_response = http.request(post_request)
  puts "Tools list response: #{tools_response.code}"

  if tools_response.code == "200"
    parsed = JSON.parse(tools_response.body)
    if parsed["result"] && parsed["result"]["tools"]
      tools = parsed["result"]["tools"]
      puts "✅ Found #{tools.length} tools:"
      tools.each { |tool| puts "  - #{tool['name']}: #{tool['description']}" }
    end
  else
    puts "❌ Tools list failed: #{tools_response.body[0..200]}"
  end

  puts "\n4. Testing echo tool..."
  echo_request = {
    jsonrpc: "2.0",
    id: 2,
    method: "tools/call",
    params: {
      name: "echo",
      arguments: { message: "Hello, MCP!" }
    }
  }.to_json

  echo_post = Net::HTTP::Post.new(uri.path)
  echo_post['Content-Type'] = 'application/json'
  echo_post.body = echo_request

  echo_response = http.request(echo_post)
  puts "Echo response: #{echo_response.code}"

  if echo_response.code == "200"
    parsed = JSON.parse(echo_response.body)
    if parsed["result"]
      puts "✅ Echo tool works!"
      puts "Response: #{parsed['result']}"
    end
  else
    puts "❌ Echo tool failed: #{echo_response.body[0..200]}"
  end

rescue => e
  puts "❌ Test failed: #{e.message}"
  puts e.backtrace.first(3)
ensure
  puts "\n5. Shutting down server..."
  server.stop
  server_thread.kill
end

puts "\n" + "=" * 40
puts "Test completed"
puts "=" * 40
