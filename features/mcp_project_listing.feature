Feature: MCP Project Listing Tool
  As a developer
  I want to use the MCP list_projects tool
  So that I can retrieve information about all projects in the system

  Scenario: List projects when none exist
    When I call the MCP "list_projects" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 0 projects"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "0"

  Scenario: List projects when some exist
    Given I am on the projects list page
    And I click the "Create" button
    And I fill in "project[name]" with "Test Project"
    And I fill in "project[description]" with "A test project"
    And I click the submit button
    When I call the MCP "list_projects" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 projects"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"
