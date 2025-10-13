require 'rails_helper'

require_relative '../../../app/mcp/tools/list_projects_tool'

RSpec.describe ListProjectsTool, type: :model do
  describe '.call' do
    let(:server_context) { { request_id: 'test-123' } }

    context 'when no projects exist' do
      it 'returns empty projects list' do
        response = ListProjectsTool.call(server_context: server_context)

        expect(response).to be_a(MCP::Tool::Response)
        expect(response.structured_content).to include(
          success: true,
          action: "list_projects",
          data: [],
          count: 0
        )
        expect(response.content).to be_an(Array)
        expect(response.content.first).to include(
          type: "text",
          text: "Found 0 projects"
        )
      end
    end

    context 'when projects exist' do
      let!(:project1) do
        Project.create!(
          name: 'Test Project 1',
          description: 'First test project',
          git_remote: 'https://github.com/test/project1'
        )
      end

      let!(:project2) do
        Project.create!(
          name: 'Test Project 2',
          description: 'Second test project',
          git_remote: 'https://github.com/test/project2'
        )
      end

      it 'returns all projects with correct structure' do
        response = ListProjectsTool.call(server_context: server_context)

        expect(response).to be_a(MCP::Tool::Response)

        structured_content = response.structured_content
        expect(structured_content[:success]).to be true
        expect(structured_content[:action]).to eq("list_projects")
        expect(structured_content[:count]).to eq(2)
        expect(structured_content[:data]).to be_an(Array)
        expect(structured_content[:data].length).to eq(2)

        first_project = structured_content[:data].first
        expect(first_project).to include(
          id: project1.id,
          name: 'Test Project 1',
          description: 'First test project',
          git_remote: 'https://github.com/test/project1'
        )
        expect(first_project[:created_at]).to be_present
        expect(first_project[:created_at]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
      end

      it 'returns text content with correct count' do
        response = ListProjectsTool.call(server_context: server_context)

        expect(response.content).to be_an(Array)
        expect(response.content.first[:type]).to eq("text")
        expect(response.content.first[:text]).to eq("Found 2 projects")
      end
    end

    context 'error handling' do
      it 'handles database errors gracefully' do
        allow(Project).to receive(:all).and_raise(ActiveRecord::ConnectionNotEstablished.new)

        expect {
          ListProjectsTool.call(server_context: server_context)
        }.to raise_error(ActiveRecord::ConnectionNotEstablished)
      end
    end
  end

  describe 'tool definition' do
    it 'has correct tool name' do
      expect(ListProjectsTool.tool_name).to eq("list_projects")
    end

    it 'has a description' do
      expect(ListProjectsTool.description).to eq("List all projects in the BDD system")
    end

    it 'has proper input schema' do
      schema = ListProjectsTool.input_schema
      expect(schema).to include(
        properties: {},
        required: []
      )
    end
  end
end
