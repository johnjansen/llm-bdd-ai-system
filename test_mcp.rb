#!/usr/bin/env ruby
# frozen_string_literal: true

# Simple MCP test script to isolate connection issues
require_relative 'config/environment'
require 'net/http'
require 'json'
require 'uri'

puts "=" * 50
puts "MCP Integration Test Script"
puts "=" * 50

# Test 1: Check if MCP tool classes load correctly
puts "\n1. Testing MCP tool classes..."
begin
  require_relative 'app/mcp/tools/list_projects_tool'
  require_relative 'app/mcp/tools/create_project_tool'
  require_relative 'app/mcp/tools/query_constraints_tool'
  require_relative 'app/mcp/tools/applicable_constraints_tool'

  puts "✅ All MCP tool classes loaded successfully"
  puts "   - ListProjectsTool: #{ListProjectsTool}"
  puts "   - CreateProjectTool: #{CreateProjectTool}"
  puts "   - QueryConstraintsTool: #{QueryConstraintsTool}"
  puts "   - ApplicableConstraintsTool: #{ApplicableConstraintsTool}"
rescue => e
  puts "❌ Error loading MCP tool classes: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
  exit 1
end

# Test 2: Check if MCP server can be created
puts "\n2. Testing MCP server creation..."
begin
  server = MCP::Server.new(
    name: "test-llm-bdd-system",
    version: "1.0.0",
    tools: [
      ListProjectsTool,
      CreateProjectTool,
      QueryConstraintsTool,
      ApplicableConstraintsTool
    ]
  )
  puts "✅ MCP server created successfully"
  puts "   Server name: #{server.name}"
  puts "   Server version: #{server.version}"
  puts "   Tools count: #{server.tools.count}"
rescue => e
  puts "❌ Error creating MCP server: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
  exit 1
end

# Test 3: Test JSON-RPC handling directly
puts "\n3. Testing JSON-RPC request handling..."
begin
  # Create a mock request for tools/list
  request_json = {
    jsonrpc: "2.0",
    id: "test123",
    method: "tools/list"
  }.to_json

  puts "   Request JSON: #{request_json}"

  response = server.handle_json(request_json)
  puts "✅ JSON-RPC handling works"
  puts "   Response: #{response}"

  # Parse and validate response
  parsed_response = JSON.parse(response) if response.is_a?(String)
  parsed_response ||= response

  if parsed_response.dig("result", "tools")
    tools = parsed_response.dig("result", "tools")
    puts "   Found #{tools.length} tools:"
    tools.each do |tool|
      puts "     - #{tool['name']}: #{tool['description']}"
    end
  else
    puts "   ⚠️  Unexpected response format"
  end
rescue => e
  puts "❌ Error with JSON-RPC handling: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
end

# Test 4: Test database connection and models
puts "\n4. Testing database and models..."
begin
  # Create test projects
  Project.destroy_all

  project1 = Project.create!(
    name: 'Test Project 1',
    description: 'Test description 1',
    git_remote: 'https://github.com/test/project1'
  )

  project2 = Project.create!(
    name: 'Test Project 2',
    description: 'Test description 2',
    git_remote: 'https://github.com/test/project2'
  )

  puts "✅ Database and models work"
  puts "   Created #{Project.count} test projects"
rescue => e
  puts "❌ Error with database/models: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
end

# Test 5: Test tool execution directly
puts "\n5. Testing tool execution..."
begin
  # Test ListProjectsTool
  response = ListProjectsTool.call(server_context: {})
  puts "✅ ListProjectsTool executed successfully"

  # Extract data from response content
  resource_content = response.content.find { |item| item[:type] == "resource" }
  if resource_content && resource_content[:resource] && resource_content[:resource][:data]
    projects = resource_content[:resource][:data]
    puts "   Found #{projects.length} projects:"
    projects.each do |proj|
      puts "     - #{proj[:name]} (#{proj[:git_remote]})"
    end
  else
    puts "   ⚠️  Unexpected response format from ListProjectsTool"
    puts "   Response content: #{response.content.inspect}"
  end
rescue => e
  puts "❌ Error executing ListProjectsTool: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
end

# Test 6: Test MCP client creation
puts "\n6. Testing MCP client creation..."
begin
  require 'mcp'

  # Test with a dummy URL first
  http_transport = MCP::Client::HTTP.new(url: "http://127.0.0.1:9999/mcp")
  client = MCP::Client.new(transport: http_transport)

  puts "✅ MCP client created successfully"
  puts "   Transport URL: #{http_transport.url}"
rescue => e
  puts "❌ Error creating MCP client: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
end

# Test 7: Test Rails controller directly (without HTTP)
puts "\n7. Testing Rails MCP controller directly..."
begin
  controller = McpController.new

  # Create simple mock objects
  mock_request = Struct.new(:uuid, :user_agent, :remote_ip).new(
    "test-uuid",
    "test-agent",
    "127.0.0.1"
  )

  mock_session = Struct.new(:id).new("test-session")

  # Mock the methods
  def controller.request; @mock_request; end
  def controller.session; @mock_session; end
  controller.instance_variable_set(:@mock_request, mock_request)
  controller.instance_variable_set(:@mock_session, mock_session)

  # Test server creation
  server = controller.send(:mcp_server)
  puts "✅ MCP controller server creation works"
  puts "   Server: #{server.name} v#{server.version}"

rescue => e
  puts "❌ Error testing controller: #{e.message}"
  puts "   Backtrace: #{e.backtrace.first(3).join("\n")}"
end

puts "\n" + "=" * 50
puts "Test Summary:"
puts "If all tests passed, the MCP integration should work."
puts "If any tests failed, check the error messages above."
puts "=" * 50

# Clean up test data
begin
  Project.destroy_all
  puts "\n🧹 Cleaned up test data"
rescue
  # Ignore cleanup errors
end
