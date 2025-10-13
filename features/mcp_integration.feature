Feature: Basic MCP Echo Tool
  As a developer
  I want to use the MCP echo tool
  So that I can verify MCP integration works

  Scenario: Echo tool responds correctly
    When I call the MCP echo tool with message "Hello World"
    Then I should get back "Echo: Hello World"
