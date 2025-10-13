# frozen_string_literal: true

# MCP (Model Context Protocol) Initializer
# This ensures the MCP gem is loaded before controllers attempt to use it

begin
  require 'mcp'
  Rails.logger.info "MCP gem loaded successfully"
rescue LoadError => e
  Rails.logger.error "Failed to load MCP gem: #{e.message}"
  raise e
end

# Optional: Configure MCP if needed
# MCP.configure do |config|
#   # Add any MCP configuration here
# end
