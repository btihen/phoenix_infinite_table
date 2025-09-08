defmodule ScrollTest.BillingFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ScrollTest.Billing` context.
  """

  @doc """
  Generate a invoice.
  """
  def invoice_fixture(attrs \\ %{}) do
    {:ok, invoice} =
      attrs
      |> Enum.into(%{
        filename: "some filename",
        status: "some status"
      })
      |> ScrollTest.Billing.create_invoice()

    invoice
  end
end
