# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Basic MCP Integration', type: :request do
  describe 'MCP Server' do
    context 'when accessing server info' do
      it 'returns basic server information' do
        get '/mcp'

        expect(response).to have_http_status(:ok)

        data = JSON.parse(response.body)
        expect(data['name']).to eq('LLM BDD System')
        expect(data['version']).to eq('1.0.0')
        expect(data['mcp_status']).to eq('active')
      end
    end

    context 'when listing tools' do
      it 'returns available MCP tools' do
        request_body = {
          jsonrpc: "2.0",
          id: 1,
          method: "tools/list"
        }.to_json

        post '/mcp',
             params: request_body,
             headers: { 'Content-Type' => 'application/json' }

        expect(response).to have_http_status(:ok)

        data = JSON.parse(response.body)
        expect(data['jsonrpc']).to eq('2.0')
        expect(data['id']).to eq(1)
        expect(data['result']).to be_present
        expect(data['result']['tools']).to be_an(Array)
        expect(data['result']['tools'].length).to be > 0

        # Check for echo tool
        echo_tool = data['result']['tools'].find { |tool| tool['name'] == 'echo' }
        expect(echo_tool).to be_present
        expect(echo_tool['description']).to eq('Echo back the input message')
        expect(echo_tool['inputSchema']).to be_present
      end
    end

    context 'when calling echo tool' do
      it 'echoes back the input message' do
        request_body = {
          jsonrpc: "2.0",
          id: 2,
          method: "tools/call",
          params: {
            name: "echo",
            arguments: {
              message: "Hello from RSpec!"
            }
          }
        }.to_json

        post '/mcp',
             params: request_body,
             headers: { 'Content-Type' => 'application/json' }

        expect(response).to have_http_status(:ok)

        data = JSON.parse(response.body)
        expect(data['jsonrpc']).to eq('2.0')
        expect(data['id']).to eq(2)
        expect(data['result']).to be_present
        expect(data['result']['isError']).to be false

        content = data['result']['content']
        expect(content).to be_an(Array)

        text_item = content.find { |item| item['type'] == 'text' }
        expect(text_item).to be_present
        expect(text_item['text']).to eq('Echo: Hello from RSpec!')
      end
    end

    context 'when calling non-existent tool' do
      it 'returns proper JSON-RPC error' do
        request_body = {
          jsonrpc: "2.0",
          id: 3,
          method: "tools/call",
          params: {
            name: "nonexistent_tool",
            arguments: {}
          }
        }.to_json

        post '/mcp',
             params: request_body,
             headers: { 'Content-Type' => 'application/json' }

        data = JSON.parse(response.body)
        expect(data['jsonrpc']).to eq('2.0')
        expect(data['id']).to eq(3)
        expect(data['error']).to be_present
      end
    end

    context 'when sending malformed JSON' do
      it 'returns JSON-RPC parse error' do
        post '/mcp',
             params: '{ invalid json',
             headers: { 'Content-Type' => 'application/json' }

        expect(response).to have_http_status(:ok)

        data = JSON.parse(response.body)
        expect(data['jsonrpc']).to eq('2.0')
        expect(data['error']).to be_present
        expect(data['error']['code']).to eq(-32700)
        expect(data['error']['message']).to include('Parse error')
      end
    end
  end
end
