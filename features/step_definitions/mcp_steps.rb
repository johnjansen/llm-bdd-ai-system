Given('I have projects in the system') do
  @project1 = Project.create!(
    name: 'E-commerce Platform',
    description: 'A modern e-commerce platform with user management',
    git_remote: 'https://github.com/company/ecommerce'
  )
  @project2 = Project.create!(
    name: 'Blog System', 
    description: 'Simple blog with comments and categories',
    git_remote: 'https://github.com/company/blog'
  )
end

When('I make an MCP request to list projects') do
  page.driver.post('/mcp', { action_name: 'list_projects' })
  @response = JSON.parse(page.driver.response.body)
end

Then('I should receive a JSON response with project data') do
  expect(@response['success']).to be true
  expect(@response['action']).to eq('list_projects')
  expect(@response['data']).to be_an(Array)
end

Then('the response should include project names') do
  project_names = @response['data'].map { |p| p['name'] }
  expect(project_names).to include('E-commerce Platform')
  expect(project_names).to include('Blog System')
end

Then('the response should include git remotes') do
  git_remotes = @response['data'].map { |p| p['git_remote'] }
  expect(git_remotes).to include('https://github.com/company/ecommerce')
  expect(git_remotes).to include('https://github.com/company/blog')
end

When('I make an MCP request to create a project with:') do |table|
  project_data = table.hashes.first
  page.driver.post('/mcp', project_data.merge(action_name: 'create_project'))
  @response = JSON.parse(page.driver.response.body)
  @created_project_name = project_data['name']
end

Then('a new project should be created via MCP') do
  expect(@response['success']).to be true
  expect(@response['action']).to eq('create_project')
  expect(Project.find_by(name: @created_project_name)).to be_present
end

Then('I should receive a success response') do
  expect(@response['success']).to be true
end

Given('I have a project with constraints') do
  @project = Project.create!(
    name: 'Test Project',
    description: 'A test project with constraints',  
    git_remote: 'https://github.com/test/project'
  )
  
  # Create constraint types
  @business_rules = ConstraintType.create!(
    name: 'Business Rules',
    description: 'Business logic constraints'
  )
  
  # Create constraints
  Constraint.create!(
    title: 'User Authentication Required',
    description: 'All endpoints must require user authentication',
    constraint_type: @business_rules,
    scope: 'project',
    scope_id: @project.id
  )
  
  Constraint.create!(
    title: 'General Code Quality',
    description: 'All code must follow clean code principles',
    constraint_type: @business_rules, 
    scope: 'general'
  )
end

When('I make an MCP request to list project constraints') do
  page.driver.post('/mcp', { 
    action_name: 'applicable_constraints',
    project_id: @project.id
  })
  @response = JSON.parse(page.driver.response.body)
end

Then('I should receive constraints data') do
  expect(@response['success']).to be true
  expect(@response['data']).to be_an(Array)
  expect(@response['data'].length).to be > 0
end

Then('the response should include constraint types') do
  constraint_types = @response['data'].map { |c| c['constraint_type'] }
  expect(constraint_types).to include('Business Rules')
end
