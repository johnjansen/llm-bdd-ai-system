Feature: Project Management
  As a user
  I want to manage my projects
  So that I can organize and track my development work

  Scenario: Navigate to projects from homepage
    Given I am on the homepage
    When I click on "Projects" in the tab bar
    Then I should be taken to the projects list page

  Scenario: Create a new project
    Given I am on the projects list page
    When I click the "Create" button
    And I fill in "project[name]" with "My New Project"
    And I fill in "project[description]" with "A project for testing"
    And I fill in "project[git_remote]" with "https://github.com/user/my-project"
    And I click the submit button
    Then a new project should be created
    And I should be redirected to the projects list
