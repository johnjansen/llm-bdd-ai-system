class McpController < ApplicationController
  # Skip CSRF for MCP API endpoints
  skip_before_action :verify_authenticity_token, only: [:index]
  
  def index
    case request.method
    when "GET"
      render_mcp_info
    when "POST"
      handle_mcp_request
    else
      render json: { error: "Method not supported" }, status: :method_not_allowed
    end
  end
  
  private
  
  def render_mcp_info
    render json: {
      name: "LLM BDD System",
      description: "AI-assisted BDD system for project management and constraint-guided development",
      version: "1.0.0",
      endpoints: {
        projects: {
          list: "POST /mcp with action_name=list_projects",
          create: "POST /mcp with action_name=create_project"
        },
        constraints: {
          query: "POST /mcp with action_name=query_constraints",
          applicable: "POST /mcp with action_name=applicable_constraints"
        }
      }
    }
  end
  
  def handle_mcp_request
    action = params[:action_name] # Use action_name to avoid conflict with Rails action param
    
    case action
    when "list_projects"
      list_projects_mcp
    when "create_project" 
      create_project_mcp
    when "query_constraints"
      query_constraints_mcp
    when "applicable_constraints"
      applicable_constraints_mcp
    else
      render json: { 
        error: "Unknown action: #{action}",
        available_actions: %w[list_projects create_project query_constraints applicable_constraints]
      }, status: :bad_request
    end
  end
  
  def list_projects_mcp
    projects = Project.all.map do |project|
      {
        id: project.id,
        name: project.name,
        description: project.description,
        git_remote: project.git_remote,
        created_at: project.created_at
      }
    end
    
    render json: {
      success: true,
      action: "list_projects",
      data: projects,
      count: projects.length
    }
  end
  
  def create_project_mcp
    project_params = params.permit(:name, :description, :git_remote)
    project = Project.new(project_params)
    
    if project.save
      render json: {
        success: true,
        action: "create_project", 
        data: {
          id: project.id,
          name: project.name,
          description: project.description,
          git_remote: project.git_remote
        }
      }
    else
      render json: {
        success: false,
        action: "create_project",
        errors: project.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
  
  def query_constraints_mcp
    # Query constraints with optional filtering
    constraints_query = Constraint.includes(:constraint_type)
    
    # Filter by constraint type if specified
    if params[:constraint_type].present?
      constraint_type = ConstraintType.find_by(name: params[:constraint_type])
      constraints_query = constraints_query.where(constraint_type: constraint_type) if constraint_type
    end
    
    # Filter by scope if specified
    if params[:scope].present?
      constraints_query = constraints_query.where(scope: params[:scope])
    end
    
    constraints = constraints_query.map do |constraint|
      {
        id: constraint.id,
        title: constraint.title,
        description: constraint.description,
        constraint_type: constraint.constraint_type.name,
        scope: constraint.scope,
        scope_id: constraint.scope_id,
        created_at: constraint.created_at
      }
    end
    
    render json: {
      success: true,
      action: "query_constraints",
      data: constraints,
      count: constraints.length,
      filters_applied: {
        constraint_type: params[:constraint_type],
        scope: params[:scope]
      }
    }
  end
  
  def applicable_constraints_mcp
    # Get constraints applicable to a specific development context
    user_id = params[:user_id]
    project_id = params[:project_id] 
    org_id = params[:organization_id]
    
    # Use the model method to get applicable constraints
    constraints = Constraint.applicable_to(
      user_id: user_id,
      project_id: project_id, 
      org_id: org_id
    ).includes(:constraint_type)
    
    constraint_data = constraints.map do |constraint|
      {
        id: constraint.id,
        title: constraint.title,
        description: constraint.description,
        constraint_type: constraint.constraint_type.name,
        scope: constraint.scope,
        scope_id: constraint.scope_id,
        applicable_because: determine_applicability_reason(constraint, user_id, project_id, org_id)
      }
    end
    
    render json: {
      success: true,
      action: "applicable_constraints", 
      context: {
        user_id: user_id,
        project_id: project_id,
        organization_id: org_id
      },
      data: constraint_data,
      count: constraint_data.length
    }
  end
  
  def determine_applicability_reason(constraint, user_id, project_id, org_id)
    case constraint.scope
    when "general"
      "Applies to all contexts"
    when "user" 
      constraint.scope_id == user_id.to_i ? "User-specific constraint" : nil
    when "project"
      constraint.scope_id == project_id.to_i ? "Project-specific constraint" : nil  
    when "organization"
      constraint.scope_id == org_id.to_i ? "Organization-specific constraint" : nil
    end
  end
end
