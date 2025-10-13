# frozen_string_literal: true

require 'mcp'

# Load all MCP tool classes
require_relative '../mcp/tools/list_projects_tool'
require_relative '../mcp/tools/query_constraints_tool'
require_relative '../mcp/tools/create_project_tool'
require_relative '../mcp/tools/applicable_constraints_tool'

class EchoTool < MCP::Tool
  tool_name "echo"
  description "Echo back the input message"

  input_schema(
    properties: {
      message: { type: "string", description: "Message to echo back" }
    },
    required: ["message"]
  )

  def self.call(message:, server_context: nil)
    MCP::Tool::Response.new([
      { type: "text", text: "Echo: #{message}" }
    ])
  end
end

class McpController < ApplicationController
  skip_before_action :verify_authenticity_token

  # GET /mcp - server info
  def show
    Rails.logger.info "MCP Controller: show action called (GET request)"
    Rails.logger.info "MCP Controller: request headers = #{request.headers.env.select { |k,v| k.start_with?('HTTP_') }}"
    render json: {
      name: "LLM BDD System",
      version: "1.0.0",
      mcp_status: "active"
    }
  end

  # POST /mcp - handle MCP requests
  def create
    Rails.logger.info "MCP Controller: create action called (POST request)"
    Rails.logger.info "MCP Controller: request.body = #{request.body.read}"
    request.body.rewind  # Reset body after reading for logging
    Rails.logger.info "MCP Controller: Content-Type = #{request.content_type}"
    Rails.logger.info "MCP Controller: params = #{params.except(:controller, :action).inspect}"

    server = MCP::Server.new(
      name: "llm-bdd-system",
      version: "1.0.0",
      tools: [
        EchoTool,
        ListProjectsTool,
        QueryConstraintsTool,
        CreateProjectTool,
        ApplicableConstraintsTool
      ]
    )

    begin
      response = server.handle_json(request.body.read)
      Rails.logger.info "MCP Controller: server response = #{response}"
      render(json: response)
    rescue => e
      Rails.logger.error "MCP Controller: Error = #{e.class}: #{e.message}"
      Rails.logger.error "MCP Controller: Backtrace = #{e.backtrace.first(5).join("\n")}"
      raise e
    end
  end
end
