Feature: MCP Project Constraints Tool
  As a developer
  I want to use the MCP applicable_constraints tool
  So that I can find constraints that apply to specific development contexts

  Background:
    Given the following constraint types exist:
      | name                | description                             |
      | Business Rules      | Constraints related to business logic   |
      | Technical Standards | Technical implementation constraints    |
      | Security Policies   | Security and access control constraints |

  Scenario: Get applicable constraints when none exist
    When I call the MCP "applicable_constraints" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 0 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "0"

  Scenario: Get general constraints that apply to all contexts
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Universal Code Standard"
    And I fill in constraint "Description" with "Applies to all development work"
    And I select constraint "Technical Standards" from "Constraint type"
    And I click constraint "Create Constraint"
    When I call the MCP "applicable_constraints" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Get constraints for a specific project context
    Given I am on the projects list page
    And I click the "Create" button
    And I fill in "project[name]" with "Test Project"
    And I fill in "project[description]" with "A test project"
    And I click the submit button
    And I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Project Specific Rule"
    And I fill in constraint "Description" with "Only applies to this project"
    And I select constraint "Business Rules" from "Constraint type"
    And I select "Project-specific" from "Scope"
    And I click constraint "Create Constraint"
    When I call the MCP "applicable_constraints" tool with arguments:
      | project_id | 1 |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Get constraints for a user context
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "User Specific Policy"
    And I fill in constraint "Description" with "Security policy for specific user"
    And I select constraint "Security Policies" from "Constraint type"
    And I select "User-specific" from "Scope"
    And I click constraint "Create Constraint"
    When I call the MCP "applicable_constraints" tool with arguments:
      | user_id | 1 |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Get constraints for an organization context
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Organization Wide Standard"
    And I fill in constraint "Description" with "Applies to entire organization"
    And I select constraint "Technical Standards" from "Constraint type"
    And I select "Organization-specific" from "Scope"
    And I click constraint "Create Constraint"
    When I call the MCP "applicable_constraints" tool with arguments:
      | organization_id | 1 |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Get mixed applicable constraints for multiple contexts
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "General Security Rule"
    And I fill in constraint "Description" with "Applies to everyone"
    And I select constraint "Security Policies" from "Constraint type"
    And I click constraint "Create Constraint"
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Project Technical Standard"
    And I fill in constraint "Description" with "Project specific technical rule"
    And I select constraint "Technical Standards" from "Constraint type"
    And I select "Project-specific" from "Scope"
    And I click constraint "Create Constraint"
    When I call the MCP "applicable_constraints" tool with arguments:
      | project_id | 1 |
      | user_id    | 1 |
    Then the MCP response should be successful
    And the MCP response should contain "Found 2 applicable constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "2"

  Scenario: Verify context information is included in response
    When I call the MCP "applicable_constraints" tool with arguments:
      | project_id      |  42 |
      | user_id         | 123 |
      | organization_id |   5 |
    Then the MCP response should be successful
    And the MCP response should have resource data
    And the resource data should have "context.project_id" equal to "42"
    And the resource data should have "context.user_id" equal to "123"
    And the resource data should have "context.organization_id" equal to "5"
