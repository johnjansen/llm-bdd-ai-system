Feature: Constraint Deletion from Constraint Type Page
  As a user managing constraints
  I want to be able to delete constraints from the constraint type page
  So that I can remove unwanted constraints efficiently

  Background:
    Given I have a constraint type called "Test Rules"
    And the constraint type has a constraint called "Test Constraint" with description "A test constraint to be deleted"

  Scenario: Delete constraint from constraint type page
    When I visit the constraint type page for "Test Rules"
    Then I should see the constraint "Test Constraint"
    And I should see a "Delete" button for the constraint
    When I click the "Delete" button for "Test Constraint"
    And I confirm the deletion
    Then I should be redirected to the constraint type page
    And I should see the message "Constraint was successfully destroyed"
    And I should not see the constraint "Test Constraint"

  Scenario: Delete button requires confirmation
    # This scenario verifies the confirmation dialog is properly configured
    # without relying on JavaScript execution in headless testing
    When I visit the constraint type page for "Test Rules"
    Then the "Delete" button for "Test Constraint" should have a confirmation dialog
    And the confirmation message should ask "Are you sure you want to delete this constraint?"

  Scenario: Multiple constraints can each be deleted individually
    Given the constraint type has a constraint called "Second Constraint" with description "Another test constraint"
    When I visit the constraint type page for "Test Rules"
    Then I should see the constraint "Test Constraint"
    And I should see the constraint "Second Constraint"
    And I should see a "Delete" button for the constraint "Test Constraint"
    And I should see a "Delete" button for the constraint "Second Constraint"
