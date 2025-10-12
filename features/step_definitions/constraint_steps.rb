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
  else
    click_button(link_text)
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
  if !page.has_select?('constraint[scope]', selected: /.*/)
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
