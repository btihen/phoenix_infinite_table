defmodule ScrollTest.Billing.Invoice do
  use Ecto.Schema
  import Ecto.Changeset

  schema "invoices" do
    field :filename, :string
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(invoice, attrs) do
    invoice
    |> cast(attrs, [:filename, :status])
    |> validate_required([:filename, :status])
  end
end
