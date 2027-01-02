@browser @epic:E1:_Project_foundation_&_CI/CD @SCRUM-40
Feature: Home page

  Rule: The application loads in a browser

    Scenario: The home page shows its title
      When I open the application
      Then I see the title "Scheduler"
