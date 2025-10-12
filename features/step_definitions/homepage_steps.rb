Given('I am on the homepage') do
  visit root_path
end

Then('I should see a {string} link') do |link_text|
  expect(page).to have_link(link_text)
end

When('I click on {string}') do |link_text|
  click_link(link_text)
end

Then('I should be taken to the projects list page') do
  expect(page).to have_current_path(projects_path)
  expect(page).to have_content('Projects')
end

Then('I should be taken to the constraints list page') do
  expect(page).to have_current_path(constraints_path)  
  expect(page).to have_content('Constraints')
end
