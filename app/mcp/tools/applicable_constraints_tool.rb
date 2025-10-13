# frozen_string_literal: true

require 'mcp'

class ApplicableConstraintsTool < MCP::Tool
  tool_name "applicable_constraints"
  description "Get constraints applicable to a specific development context"

  input_schema(
    properties: {
      user_id: { type: "integer", description: "User ID" },
      project_id: { type: "integer", description: "Project ID" },
      organization_id: { type: "integer", description: "Organization ID" }
    },
    required: []
  )

  def self.call(user_id: nil, project_id: nil, organization_id: nil, server_context:)
    constraints = Constraint.applicable_to(
      user_id: user_id,
      project_id: project_id,
      org_id: organization_id
    ).includes(:constraint_type)

    constraint_data = constraints.map do |constraint|
      {
        id: constraint.id,
        title: constraint.title,
        description: constraint.description,
        constraint_type: constraint.constraint_type.name,
        scope: constraint.scope,
        scope_id: constraint.scope_id,
        applicable_because: determine_applicability_reason(constraint, user_id, project_id, organization_id)
      }
    end

    result = {
      success: true,
      context: {
        user_id: user_id,
        project_id: project_id,
        organization_id: organization_id
      },
      data: constraint_data,
      count: constraint_data.length
    }

    MCP::Tool::Response.new([
      { type: "text", text: "Found #{constraint_data.length} applicable constraints" },
      { type: "resource", resource: result }
    ])
  end

  private

  def self.determine_applicability_reason(constraint, user_id, project_id, org_id)
    return "Applies to all contexts" if constraint.scope == "general"

    scope_matches = {
      "user" => user_id&.to_i == constraint.scope_id,
      "project" => project_id&.to_i == constraint.scope_id,
      "organization" => org_id&.to_i == constraint.scope_id
    }

    if scope_matches[constraint.scope]
      "#{constraint.scope.humanize}-specific constraint"
    else
      "General constraint"
    end
  end
end
