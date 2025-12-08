namespace :migrate_data do
  desc "Import data from old Swaddling Clothes database"
  task from_old_db: :environment do
    # This task expects the old database to be accessible via OLD_DATABASE_URL environment variable
    # Usage: OLD_DATABASE_URL=postgres://... bin/rails migrate_data:from_old_db

    require "pg"

    old_db_url = ENV["OLD_DATABASE_URL"]
    if old_db_url.blank?
      puts "ERROR: OLD_DATABASE_URL environment variable must be set"
      puts "Usage: OLD_DATABASE_URL=postgres://user:pass@host/db bin/rails migrate_data:from_old_db"
      exit 1
    end

    puts "Connecting to old database..."
    old_conn = PG.connect(old_db_url)

    # Keep track of ID mappings (old_id => new_id)
    category_map = {}
    item_map = {}
    client_map = {}
    child_map = {}
    visit_map = {}

    ActiveRecord::Base.transaction do
      # 1. Migrate Categories
      puts "\n=== Migrating Categories ==="
      old_conn.exec("SELECT * FROM categories ORDER BY id").each do |row|
        category = Category.create!(name: row["name"])
        category_map[row["id"].to_i] = category.id
        puts "  Created category: #{category.name}"
      end
      puts "  Total: #{Category.count} categories"

      # 2. Migrate Items (depends on categories)
      puts "\n=== Migrating Items ==="
      old_conn.exec("SELECT * FROM items ORDER BY id").each do |row|
        item = Item.create!(
          name: row["name"],
          available: row["available"] == "t",
          category_id: category_map[row["category_id"].to_i],
          default_amount: row["default_amount"]&.to_i || 1
        )
        item_map[row["id"].to_i] = item.id
        puts "  Created item: #{item.name}"
      end
      puts "  Total: #{Item.count} items"

      # 3. Migrate Clients
      puts "\n=== Migrating Clients ==="
      old_conn.exec("SELECT * FROM clients ORDER BY id").each do |row|
        client = Client.create!(
          first_name: row["first_name"],
          last_name: row["last_name"],
          address: row["address"],
          city: row["city"],
          state: row["state"],
          zip: row["zip"],
          phone: row["phone"],
          email: row["email"],
          contact_preference: row["contact_preference"],
          is_pregnant: row["is_pregnant"] == "t",
          referral_source: row["referral_source"],
          has_home_church: row["has_home_church"] == "t",
          interested_in_our_congregation: row["interested_in_our_congregation"] == "t",
          current_needs: row["current_needs"]
        )
        client_map[row["id"].to_i] = client.id
        puts "  Created client: #{client.full_name}"
      end
      puts "  Total: #{Client.count} clients"

      # 4. Migrate Children (depends on clients)
      puts "\n=== Migrating Children ==="
      old_conn.exec("SELECT * FROM children ORDER BY id").each do |row|
        child = Child.create!(
          first_name: row["first_name"],
          last_name: row["last_name"],
          date_of_birth: row["date_of_birth"],
          client_id: client_map[row["client_id"].to_i]
        )
        child_map[row["id"].to_i] = child.id
        puts "  Created child: #{child.first_name} #{child.last_name}"
      end
      puts "  Total: #{Child.count} children"

      # 5. Create a default user for imported visits
      puts "\n=== Creating import user ==="
      import_user = User.find_or_create_by!(email_address: "import@swaddlingclothes.org") do |u|
        u.name = "Data Import"
        u.password = SecureRandom.hex(32)
        u.admin = false
      end
      puts "  Import user ID: #{import_user.id}"

      # 6. Migrate Visits (depends on clients, assigned to import user)
      puts "\n=== Migrating Visits ==="
      old_conn.exec("SELECT * FROM visits ORDER BY id").each do |row|
        visit = Visit.create!(
          date: row["date"],
          client_id: client_map[row["client_id"].to_i],
          user_id: import_user.id
        )
        visit_map[row["id"].to_i] = visit.id
        puts "  Created visit: #{visit.date} for client #{visit.client.full_name}"
      end
      puts "  Total: #{Visit.count} visits"

      # 7. Migrate VisitItems (depends on visits and items)
      puts "\n=== Migrating Visit Items ==="
      count = 0
      old_conn.exec("SELECT * FROM visit_items ORDER BY id").each do |row|
        VisitItem.create!(
          visit_id: visit_map[row["visit_id"].to_i],
          item_id: item_map[row["item_id"].to_i],
          amount: row["amount"].to_i
        )
        count += 1
      end
      puts "  Total: #{count} visit items"

      puts "\n=== Migration Complete ==="
      puts "Categories: #{Category.count}"
      puts "Items: #{Item.count}"
      puts "Clients: #{Client.count}"
      puts "Children: #{Child.count}"
      puts "Visits: #{Visit.count}"
      puts "Visit Items: #{VisitItem.count}"
    end

    old_conn.close
  end

  desc "Create admin user"
  task create_admin: :environment do
    email = ENV["ADMIN_EMAIL"]
    password = ENV["ADMIN_PASSWORD"]
    name = ENV["ADMIN_NAME"] || "Admin"

    if email.blank? || password.blank?
      puts "ERROR: ADMIN_EMAIL and ADMIN_PASSWORD must be set"
      puts "Usage: ADMIN_EMAIL=admin@example.com ADMIN_PASSWORD=secret ADMIN_NAME='Admin User' bin/rails migrate_data:create_admin"
      exit 1
    end

    user = User.find_or_initialize_by(email_address: email)
    user.name = name
    user.password = password
    user.password_confirmation = password
    user.admin = true

    if user.save
      puts "Admin user created/updated: #{user.email_address}"
    else
      puts "ERROR: #{user.errors.full_messages.join(', ')}"
      exit 1
    end
  end
end
