# Create admin user
admin = User.find_or_create_by!(email_address: "admin@example.com") do |u|
  u.name = "Admin User"
  u.password = "password123"
  u.admin = true
end
puts "Created admin user: #{admin.email_address} (password: password123)"

# Create regular employee
employee = User.find_or_create_by!(email_address: "employee@example.com") do |u|
  u.name = "Employee User"
  u.password = "password123"
  u.admin = false
end
puts "Created employee user: #{employee.email_address} (password: password123)"

# Create categories
categories = {}
["Diapers", "Formula", "Clothing", "Wipes", "Large Items"].each do |name|
  categories[name] = Category.find_or_create_by!(name: name)
end
puts "Created #{categories.count} categories"

# Create items
items_data = [
  { name: "Newborn Diapers", category: "Diapers", default_amount: 1 },
  { name: "Size 1 Diapers", category: "Diapers", default_amount: 1 },
  { name: "Size 2 Diapers", category: "Diapers", default_amount: 1 },
  { name: "Size 3 Diapers", category: "Diapers", default_amount: 1 },
  { name: "Size 4 Diapers", category: "Diapers", default_amount: 1 },
  { name: "Size 5 Diapers", category: "Diapers", default_amount: 1 },
  { name: "Baby Wipes", category: "Wipes", default_amount: 2 },
  { name: "Similac Formula", category: "Formula", default_amount: 1 },
  { name: "Enfamil Formula", category: "Formula", default_amount: 1 },
  { name: "Newborn Onesies", category: "Clothing", default_amount: 3 },
  { name: "0-3 Month Outfits", category: "Clothing", default_amount: 2 },
  { name: "3-6 Month Outfits", category: "Clothing", default_amount: 2 },
  { name: "Car Seat", category: "Large Items", default_amount: 1 },
  { name: "Stroller", category: "Large Items", default_amount: 1 },
  { name: "Pack-n-Play", category: "Large Items", default_amount: 1 },
]

items_data.each do |data|
  Item.find_or_create_by!(name: data[:name]) do |item|
    item.category = categories[data[:category]]
    item.default_amount = data[:default_amount]
    item.available = true
  end
end
puts "Created #{Item.count} items"

# Create sample clients
clients_data = [
  { first_name: "Jane", last_name: "Doe", phone: "555-0101", city: "Springfield" },
  { first_name: "Mary", last_name: "Smith", phone: "555-0102", city: "Springfield" },
  { first_name: "Sarah", last_name: "Johnson", phone: "555-0103", city: "Shelbyville" },
]

clients_data.each do |data|
  client = Client.find_or_create_by!(first_name: data[:first_name], last_name: data[:last_name]) do |c|
    c.phone = data[:phone]
    c.city = data[:city]
    c.state = "IL"
  end

  # Add a child
  Child.find_or_create_by!(first_name: "Baby", client: client) do |child|
    child.last_name = client.last_name
    child.date_of_birth = rand(1..24).months.ago.to_date
  end
end
puts "Created #{Client.count} clients with children"

puts "\nSeeding complete!"
puts "Login with: admin@example.com / password123"
