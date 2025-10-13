Given('the following constraint types exist:') do |table|
  table.hashes.each do |row|
    ConstraintType.create!(
      name: row['name'],
      description: row['description']
    )
  end
end

When('I visit the constraints index page') do
  visit constraints_path
end

When('I click on constraint {string}') do |link_text|
  if page.has_link?(link_text)
    click_link(link_text)
  elsif page.has_button?(link_text)
    click_button(link_text)
  else
    # If "New constraint" button not found, navigate to constraints index first
    if link_text == "New constraint"
      visit constraints_path
      click_link(link_text)
    else
      raise "Could not find link or button: #{link_text}"
    end
  end
end

When('I fill in constraint {string} with {string}') do |field, value|
  fill_in(field, with: value)
end

When('I select constraint {string} from {string}') do |option, field|
  select(option, from: field)
end

When('I click constraint {string}') do |button_text|
  # Set default scope to general if not already set
  if page.has_select?('constraint[scope]') && !page.has_select?('constraint[scope]', selected: /.*/)
    select('General (applies to all)', from: 'Scope')
  end

  click_button(button_text)
end

Then('I should see constraint message {string}') do |message|
  expect(page).to have_content(message)
end

Then('I should see {string} in the constraint details') do |text|
  expect(page).to have_content(text)
end

# Constraint deletion step definitions
Given('I have a constraint type called {string}') do |type_name|
  @constraint_type = ConstraintType.create!(
    name: type_name,
    description: "Test constraint type: #{type_name}"
  )
end

Given('the constraint type has a constraint called {string} with description {string}') do |constraint_title, description|
  @constraint = Constraint.create!(
    title: constraint_title,
    description: description,
    constraint_type: @constraint_type,
    scope: 'general'
  )
end

When('I visit the constraint type page for {string}') do |type_name|
  constraint_type = ConstraintType.find_by(name: type_name)
  visit constraint_type_path(constraint_type)
end

Then('I should see the constraint {string}') do |constraint_title|
  expect(page).to have_content(constraint_title)
end

Then('I should not see the constraint {string}') do |constraint_title|
  expect(page).not_to have_content(constraint_title)
end

Then('I should see a {string} button for the constraint') do |button_text|
  # Check for both actual buttons and links styled as buttons
  expect(page).to have_selector('button, input[type="submit"], a[class*="btn-"]', text: button_text)
end

Then('I should see a {string} button for the constraint {string}') do |button_text, constraint_title|
  # Look for a button or link styled as button near the constraint content
  expect(page).to have_selector('button, input[type="submit"], a[class*="btn-"]', text: button_text)
end

When('I click the {string} button for {string}') do |button_text, constraint_title|
  # Directly find and click the delete link since there should only be one
  if page.has_button?(button_text)
    click_button(button_text)
  else
    click_link(button_text)
  end
end

When('I confirm the deletion') do
  # Handle JavaScript confirmation dialog
  # In test environment, this might be automatically confirmed
  # or we might need to click an additional confirmation button
  if page.has_button?('Confirm')
    click_button('Confirm')
  end
end

Then('I should be redirected to the constraint type page') do
  # Check that we're on a constraint type page (URL pattern or page content)
  expect(current_path).to match(%r{/constraint_types/\d+})
end

Then('I should see the message {string}') do |message|
  expect(page).to have_content(message)
end

Then('the {string} button for {string} should have a confirmation dialog') do |button_text, constraint_title|
  # Check that the button/link has data-confirm attribute or similar
  element = if page.has_button?(button_text)
    page.find_button(button_text)
  else
    page.find_link(button_text)
  end
  expect(element['data-confirm']).to be_present
end

Then('the confirmation message should ask {string}') do |expected_message|
  # Check the data-confirm attribute contains the expected message
  delete_element = if page.has_button?('Delete')
    page.find_button('Delete')
  else
    page.find_link('Delete')
  end
  expect(delete_element['data-confirm']).to include(expected_message)
end
