Feature: MCP Comprehensive Constraint Listing Tool
  As a developer
  I want to use the MCP query_constraints tool
  So that I can retrieve and filter constraints in the system

  Background:
    Given the following constraint types exist:
      | name                | description                             |
      | Business Rules      | Constraints related to business logic   |
      | Technical Standards | Technical implementation constraints    |
      | Security Policies   | Security and access control constraints |

  Scenario: Query constraints when none exist
    When I call the MCP "query_constraints" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 0 constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "0"

  Scenario: Query constraints when some exist
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "User Data Protection"
    And I fill in constraint "Description" with "All user data must be encrypted"
    And I select constraint "Security Policies" from "Constraint type"
    And I click constraint "Create Constraint"
    When I call the MCP "query_constraints" tool
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Filter constraints by constraint type
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Code Review Required"
    And I fill in constraint "Description" with "All code must be reviewed"
    And I select constraint "Technical Standards" from "Constraint type"
    And I click constraint "Create Constraint"
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Business Logic Rule"
    And I fill in constraint "Description" with "Follow business rules"
    And I select constraint "Business Rules" from "Constraint type"
    And I click constraint "Create Constraint"
    When I call the MCP "query_constraints" tool with arguments:
      | constraint_type | Technical Standards |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Filter constraints by scope
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "General Rule"
    And I fill in constraint "Description" with "Applies to everyone"
    And I select constraint "Business Rules" from "Constraint type"
    And I click constraint "Create Constraint"
    When I call the MCP "query_constraints" tool with arguments:
      | scope | general |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"

  Scenario: Query with multiple filters
    Given I visit the constraints index page
    And I click on constraint "New constraint"
    And I fill in constraint "Title" with "Security Standard"
    And I fill in constraint "Description" with "Security must be maintained"
    And I select constraint "Security Policies" from "Constraint type"
    And I click constraint "Create Constraint"
    When I call the MCP "query_constraints" tool with arguments:
      | constraint_type | Security Policies |
      | scope           | general           |
    Then the MCP response should be successful
    And the MCP response should contain "Found 1 constraints"
    And the MCP response should have resource data
    And the resource data should have "success" equal to "true"
    And the resource data should have "count" equal to "1"
