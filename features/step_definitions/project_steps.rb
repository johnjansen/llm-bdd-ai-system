Given('I am on the projects list page') do
  visit projects_path
end

When('I click the {string} button') do |button_text|
  # Try link first, then button
  if page.has_link?(button_text)
    click_link(button_text)
  else
    click_button(button_text)
  end
end

When('I fill in {string} with {string}') do |field, value|
  fill_in(field, with: value)
end

When('I click the submit button') do
  click_button('Create Project') # Use the actual button text
end

Then('a new project should be created') do
  expect(Project.count).to eq(1)
  expect(Project.last.name).to eq('My New Project')
end

Then('I should be redirected to the projects list') do
  expect(page).to have_current_path(projects_path)
end

When('I click on {string} in the tab bar') do |link_text|
  click_link(link_text)
end
