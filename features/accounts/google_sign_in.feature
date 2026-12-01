@accounts @US-16 @wip
Feature: Google sign in
  As a student
  I want to sign in with my Google account
  So that I do not need another password

  Scenario: A new student creates an account with Google
    Given a Google account with the email "ana@example.com"
    When I continue with Google
    And I accept the terms and create my account
    Then I should be signed in
    And I should have the student role

  Scenario: The terms are required to create an account with Google
    Given a Google account with the email "ana@example.com"
    When I continue with Google
    And I create my account without accepting the terms
    Then I should see an error about accepting the terms
    And I should not be signed in

  Scenario: A student with a password signs in with Google
    Given a user exists with the email "ana@example.com"
    And a Google account with the email "ana@example.com"
    When I continue with Google
    Then I should be signed in
    And I should see that my password was replaced

  Scenario: An unconfirmed Google email is rejected
    Given an unconfirmed Google account with the email "ana@example.com"
    When I continue with Google
    Then I should see that the email is not confirmed
    And I should not be signed in

  Scenario: A visitor cancels at Google
    Given a visitor who cancels at Google
    When I continue with Google
    Then I should see that the Google sign in failed
    And I should not be signed in
