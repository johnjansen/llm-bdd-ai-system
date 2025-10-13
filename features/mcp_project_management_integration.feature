Feature: MCP Project Management Integration Tool
  As a developer
  I want to use the MCP create_project tool
  So that I can create new projects through the MCP interface

  Scenario: Create a project with all fields
    When I call the MCP "create_project" tool with arguments:
      | name        | My Test Project                      |
      | description | A comprehensive test project         |
      | git_remote  | https://github.com/user/test-project |
    Then the MCP response should be successful
    And the MCP response should contain "Successfully created project: My Test Project"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "action" equal to "create_project"

  Scenario: Create a project with only required fields
    When I call the MCP "create_project" tool with arguments:
      | name | Minimal Project |
    Then the MCP response should be successful
    And the MCP response should contain "Successfully created project: Minimal Project"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"

  Scenario: Verify created project is accessible via list_projects
    Given I call the MCP "create_project" tool with arguments:
      | name        | Listable Project                  |
      | description | Should appear in project listings |
    When I call the MCP "list_projects" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 projects"
    And the MCP response should have resource data
    And the resource data should have "count" equal to "1"

  Scenario: Create multiple projects
    Given I call the MCP "create_project" tool with arguments:
      | name | First Project |
    And I call the MCP "create_project" tool with arguments:
      | name | Second Project |
    When I call the MCP "list_projects" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 2 projects"
    And the resource data should have "count" equal to "2"

  Scenario: Handle project creation with duplicate names
    Given I call the MCP "create_project" tool with arguments:
      | name | Duplicate Project |
    When I call the MCP "create_project" tool with arguments:
      | name | Duplicate Project |
    Then the MCP response should be successful
    And the MCP response should contain "Successfully created project: Duplicate Project"
