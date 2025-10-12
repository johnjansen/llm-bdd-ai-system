Feature: MCP Integration
  As a developer using LLM tools
  I want the application to integrate with Model Context Protocol
  So that I can manage projects and constraints through LLM interfaces

  Scenario: MCP lists projects
    Given I have projects in the system
    When I make an MCP request to list projects
    Then I should receive a JSON response with project data
    And the response should include project names
    And the response should include git remotes

  Scenario: MCP creates a new project  
    When I make an MCP request to create a project with:
      | name        | Test Project              |
      | description | A test project via MCP    |
      | git_remote  | https://github.com/test   |
    Then a new project should be created via MCP
    And I should receive a success response

  Scenario: MCP lists constraints for a project
    Given I have a project with constraints
    When I make an MCP request to list project constraints
    Then I should receive constraints data
    And the response should include constraint types
