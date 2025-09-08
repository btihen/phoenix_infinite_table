# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     ScrollTest.Repo.insert!(%ScrollTest.SomeSchema{})
#

import Ecto.Query
alias ScrollTest.Repo
alias ScrollTest.Billing.Invoice

# Clear existing invoices (optional - remove this line if you want to keep existing data)
Repo.delete_all(Invoice)

# Invoice statuses
statuses = ["created", "paid", "rejected"]

# Create invoices in batches for better performance
batch_size = 1000
total_records = 5_000

# Generate 10,000 invoice records
IO.puts("Generating #{total_records} invoice records...")

for batch_start <- 0..(total_records - 1)//batch_size do
  batch_end = min(batch_start + batch_size - 1, total_records - 1)
  batch_records = batch_end - batch_start + 1

  IO.puts(
    "Creating batch #{div(batch_start, batch_size) + 1} (records #{batch_start + 1} to #{batch_end + 1})"
  )

  invoices =
    for _i <- 1..batch_records do
      now = DateTime.truncate(DateTime.utc_now(), :second)

      %{
        filename: "#{Faker.File.file_name()}.pdf",
        status: Enum.random(statuses),
        inserted_at: now,
        updated_at: now
      }
    end

  Repo.insert_all(Invoice, invoices)
end

IO.puts("✅ Successfully created #{total_records} invoice records!")

# Print some statistics
created_count = Repo.aggregate(from(i in Invoice, where: i.status == "created"), :count)
paid_count = Repo.aggregate(from(i in Invoice, where: i.status == "paid"), :count)
rejected_count = Repo.aggregate(from(i in Invoice, where: i.status == "rejected"), :count)

IO.puts("\n📊 Invoice Statistics:")
IO.puts("Created: #{created_count}")
IO.puts("Paid: #{paid_count}")
IO.puts("Rejected: #{rejected_count}")
IO.puts("Total: #{created_count + paid_count + rejected_count}")
