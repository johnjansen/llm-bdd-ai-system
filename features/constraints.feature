Feature: Constraint Management
  As a developer and system administrator
  I want to manage constraints and constraint types
  So that I can organize and track development rules and policies

  Background:
    Given the following constraint types exist:
      | name                | description                             |
      | Business Rules      | Constraints related to business logic   |
      | Technical Standards | Technical implementation constraints    |
      | Security Policies   | Security and access control constraints |

  Scenario: Create a new constraint
    When I visit the constraints index page
    And I click on constraint "New constraint"  
    And I fill in constraint "Title" with "User Registration Rules"
    And I fill in constraint "Description" with "Users must provide valid email and password"
    And I select constraint "Business Rules" from "Constraint type"
    And I click constraint "Create Constraint"
    Then I should see constraint message "Constraint was successfully created"
    And I should see "User Registration Rules" in the constraint details
