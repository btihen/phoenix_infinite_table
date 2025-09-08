defmodule ScrollTest.Repo.Migrations.CreateInvoices do
  use Ecto.Migration

  def change do
    create table(:invoices) do
      add :filename, :string
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
