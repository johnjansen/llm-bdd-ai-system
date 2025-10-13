# frozen_string_literal: true

When('I call the MCP echo tool with message {string}') do |message|
  request_body = {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/call",
    params: {
      name: "echo",
      arguments: {
        message: message
      }
    }
  }.to_json

  page.driver.post('/mcp', request_body, { 'Content-Type' => 'application/json' })
  @test_message = message
end

Then('I should get back {string}') do |expected_response|
  expect(page.driver.response.status).to eq(200)

  response_data = JSON.parse(page.driver.response.body)
  expect(response_data['jsonrpc']).to eq('2.0')
  expect(response_data['result']).to be_present
  expect(response_data['result']['isError']).to be false

  content = response_data['result']['content']
  expect(content).to be_an(Array)

  text_item = content.find { |item| item['type'] == 'text' }
  expect(text_item).to be_present
  expect(text_item['text']).to eq(expected_response)
end

When('I call the MCP {string} tool') do |tool_name|
  request_body = {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/call",
    params: {
      name: tool_name,
      arguments: {}
    }
  }.to_json

  page.driver.post('/mcp', request_body, { 'Content-Type' => 'application/json' })
  @last_tool_call = tool_name
end

When('I call the MCP {string} tool with arguments:') do |tool_name, arguments_table|
  arguments = {}
  arguments_table.rows_hash.each do |key, value|
    # Try to parse as JSON first, fallback to string
    begin
      arguments[key] = JSON.parse(value)
    rescue JSON::ParserError
      arguments[key] = value
    end
  end

  request_body = {
    jsonrpc: "2.0",
    id: 1,
    method: "tools/call",
    params: {
      name: tool_name,
      arguments: arguments
    }
  }.to_json

  page.driver.post('/mcp', request_body, { 'Content-Type' => 'application/json' })
  @last_tool_call = tool_name
end

Then('the MCP response should be successful') do
  expect(page.driver.response.status).to eq(200)

  response_data = JSON.parse(page.driver.response.body)
  expect(response_data['jsonrpc']).to eq('2.0')
  expect(response_data['result']).to be_present
  expect(response_data['result']['isError']).to be false
end

Then('the MCP response should contain {string}') do |expected_text|
  expect(page.driver.response.status).to eq(200)

  response_data = JSON.parse(page.driver.response.body)
  content = response_data['result']['content']
  expect(content).to be_an(Array)

  text_item = content.find { |item| item['type'] == 'text' }
  expect(text_item).to be_present
  expect(text_item['text']).to include(expected_text)
end

Then('the MCP response should have resource data') do
  expect(page.driver.response.status).to eq(200)

  response_data = JSON.parse(page.driver.response.body)
  content = response_data['result']['content']
  expect(content).to be_an(Array)

  resource_item = content.find { |item| item['type'] == 'resource' }
  expect(resource_item).to be_present
  expect(resource_item['resource']).to be_present

  @last_resource_data = resource_item['resource']
end

Then('the resource data should have {string} equal to {string}') do |field, expected_value|
  # Auto-extract resource data if not already set
  if @last_resource_data.nil?
    expect(page.driver.response.status).to eq(200)
    response_data = JSON.parse(page.driver.response.body)
    content = response_data['result']['content']
    resource_item = content.find { |item| item['type'] == 'resource' }
    @last_resource_data = resource_item['resource'] if resource_item
  end

  expect(@last_resource_data).to be_present

  # Handle nested field access like "data.length"
  field_parts = field.split('.')
  actual_value = @last_resource_data

  field_parts.each do |part|
    if part == 'length' && actual_value.is_a?(Array)
      actual_value = actual_value.length
    else
      actual_value = actual_value[part]
    end
  end

  # Try to parse expected_value as integer, boolean, or keep as string
  begin
    expected_value = Integer(expected_value)
  rescue ArgumentError
    # Try boolean parsing
    if expected_value.downcase == "true"
      expected_value = true
    elsif expected_value.downcase == "false"
      expected_value = false
    end
    # Otherwise keep as string
  end

  expect(actual_value).to eq(expected_value)
end
