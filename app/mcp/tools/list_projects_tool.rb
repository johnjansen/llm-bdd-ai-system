# frozen_string_literal: true

require 'mcp'

class ListProjectsTool < MCP::Tool
  tool_name "list_projects"
  description "List all projects in the BDD system"

  input_schema(
    properties: {},
    required: []
  )

  def self.call(server_context:)
    projects = Project.all.map do |project|
      {
        id: project.id,
        name: project.name,
        description: project.description,
        git_remote: project.git_remote,
        created_at: project.created_at&.iso8601
      }
    end

    result = {
      success: true,
      action: "list_projects",
      data: projects,
      count: projects.length
    }

    MCP::Tool::Response.new([
      { type: "text", text: "Found #{projects.length} projects" },
      { type: "resource", resource: result }
    ])
  end
end
