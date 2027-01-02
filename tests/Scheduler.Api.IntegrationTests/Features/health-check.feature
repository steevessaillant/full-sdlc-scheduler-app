@api @epic:E1:_Project_foundation_&_CI/CD @SCRUM-40
Feature: Health check

  Rule: A running API says that it is healthy

    Scenario: The API is running
      When I ask the API if it is alive
      Then it answers "Healthy"
