Feature: Homepage Navigation
  As a user
  I want to navigate the application from the homepage
  So that I can access different sections efficiently

  Scenario: Homepage displays main navigation
    Given I am on the homepage
    Then I should see a "Projects" link
    And I should see a "Constraints" link
    And I should see a "Constraint Types" link

  Scenario: Navigate to projects from homepage
    Given I am on the homepage
    When I click on "Projects"
    Then I should be taken to the projects list page

  Scenario: Navigate to constraints from homepage
    Given I am on the homepage  
    When I click on "Constraints"
    Then I should be taken to the constraints list page
