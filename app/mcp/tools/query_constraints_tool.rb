# frozen_string_literal: true

require 'mcp'

class QueryConstraintsTool < MCP::Tool
  tool_name "query_constraints"
  description "Query constraints with optional filtering"

  input_schema(
    properties: {
      constraint_type: { type: "string", description: "Filter by constraint type name" },
      scope: { type: "string", description: "Filter by scope: general, user, project, or organization" }
    },
    required: []
  )

  def self.call(constraint_type: nil, scope: nil, server_context:)
    constraints_query = Constraint.includes(:constraint_type)

    if constraint_type.present?
      constraint_type_record = ConstraintType.find_by(name: constraint_type)
      constraints_query = constraints_query.where(constraint_type: constraint_type_record) if constraint_type_record
    end

    if scope.present?
      constraints_query = constraints_query.where(scope: scope)
    end

    constraints = constraints_query.map do |constraint|
      {
        id: constraint.id,
        title: constraint.title,
        description: constraint.description,
        constraint_type: constraint.constraint_type.name,
        scope: constraint.scope,
        scope_id: constraint.scope_id,
        created_at: constraint.created_at&.iso8601
      }
    end

    result = {
      success: true,
      data: constraints,
      count: constraints.length,
      filters_applied: {
        constraint_type: constraint_type,
        scope: scope
      }
    }

    MCP::Tool::Response.new([
      { type: "text", text: "Found #{constraints.length} constraints" },
      { type: "resource", resource: result }
    ])
  end
end
