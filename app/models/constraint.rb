class Constraint < ApplicationRecord
  belongs_to :constraint_type
  
  # Scoping: general, user, project, organization
  # scope_id: null for general, user_id/project_id/org_id for specific scopes
  validates :title, presence: true
  validates :description, presence: true
  validates :scope, inclusion: { in: %w[general user project organization] }
  
  # Associations based on scope
  belongs_to :user, optional: true, foreign_key: :scope_id, class_name: "User"
  belongs_to :project, optional: true, foreign_key: :scope_id, class_name: "Project"
  # belongs_to :organization, optional: true, foreign_key: :scope_id, class_name: "Organization"
  
  # Scopes for MCP queries
  scope :general, -> { where(scope: "general") }
  scope :for_user, ->(user_id) { where(scope: "user", scope_id: user_id) }
  scope :for_project, ->(project_id) { where(scope: "project", scope_id: project_id) }
  scope :for_organization, ->(org_id) { where(scope: "organization", scope_id: org_id) }
  
  # Query constraints applicable to a specific context
  scope :applicable_to, ->(user_id: nil, project_id: nil, org_id: nil) {
    constraints = [general]
    constraints << for_user(user_id) if user_id
    constraints << for_project(project_id) if project_id  
    constraints << for_organization(org_id) if org_id
    where(id: constraints.flat_map(&:ids))
  }
end
