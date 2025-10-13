# frozen_string_literal: true

require 'mcp'

class CreateProjectTool < MCP::Tool
  tool_name "create_project"
  description "Create a new project in the BDD system"

  input_schema(
    properties: {
      name: { type: "string", description: "The name of the project" },
      description: { type: "string", description: "A description of the project" },
      git_remote: { type: "string", description: "The git remote URL for the project" }
    },
    required: ["name"]
  )

  def self.call(name:, description: nil, git_remote: nil, server_context:)
    project = Project.new(
      name: name,
      description: description,
      git_remote: git_remote
    )

    if project.save
      result = {
        success: true,
        action: "create_project",
        project: {
          id: project.id,
          name: project.name,
          description: project.description,
          git_remote: project.git_remote,
          created_at: project.created_at&.iso8601
        }
      }

      MCP::Tool::Response.new([
        { type: "text", text: "Successfully created project: #{project.name}" },
        { type: "resource", resource: result }
      ])
    else
      result = {
        success: false,
        action: "create_project",
        errors: project.errors.full_messages
      }

      MCP::Tool::Response.new([
        { type: "text", text: "Failed to create project: #{project.errors.full_messages.join(', ')}" }
      ], error: true)
    end
  end
end
