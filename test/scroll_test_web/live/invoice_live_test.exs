defmodule ScrollTestWeb.InvoiceLiveTest do
  use ScrollTestWeb.ConnCase

  import Phoenix.LiveViewTest
  import ScrollTest.BillingFixtures

  @create_attrs %{status: "some status", filename: "some filename"}
  @update_attrs %{status: "some updated status", filename: "some updated filename"}
  @invalid_attrs %{status: nil, filename: nil}
  defp create_invoice(_) do
    invoice = invoice_fixture()

    %{invoice: invoice}
  end

  describe "Index" do
    setup [:create_invoice]

    test "lists all invoices", %{conn: conn, invoice: invoice} do
      {:ok, _index_live, html} = live(conn, ~p"/invoices")

      assert html =~ "Listing Invoices"
      assert html =~ invoice.filename
    end

    test "saves new invoice", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/invoices")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Invoice")
               |> render_click()
               |> follow_redirect(conn, ~p"/invoices/new")

      assert render(form_live) =~ "New Invoice"

      assert form_live
             |> form("#invoice-form", invoice: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#invoice-form", invoice: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/invoices")

      html = render(index_live)
      assert html =~ "Invoice created successfully"
      assert html =~ "some filename"
    end

    test "updates invoice in listing", %{conn: conn, invoice: invoice} do
      {:ok, index_live, _html} = live(conn, ~p"/invoices")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#invoices-#{invoice.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/invoices/#{invoice}/edit")

      assert render(form_live) =~ "Edit Invoice"

      assert form_live
             |> form("#invoice-form", invoice: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#invoice-form", invoice: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/invoices")

      html = render(index_live)
      assert html =~ "Invoice updated successfully"
      assert html =~ "some updated filename"
    end

    test "deletes invoice in listing", %{conn: conn, invoice: invoice} do
      {:ok, index_live, _html} = live(conn, ~p"/invoices")

      assert index_live |> element("#invoices-#{invoice.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#invoices-#{invoice.id}")
    end
  end

  describe "Show" do
    setup [:create_invoice]

    test "displays invoice", %{conn: conn, invoice: invoice} do
      {:ok, _show_live, html} = live(conn, ~p"/invoices/#{invoice}")

      assert html =~ "Show Invoice"
      assert html =~ invoice.filename
    end

    test "updates invoice and returns to show", %{conn: conn, invoice: invoice} do
      {:ok, show_live, _html} = live(conn, ~p"/invoices/#{invoice}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/invoices/#{invoice}/edit?return_to=show")

      assert render(form_live) =~ "Edit Invoice"

      assert form_live
             |> form("#invoice-form", invoice: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#invoice-form", invoice: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/invoices/#{invoice}")

      html = render(show_live)
      assert html =~ "Invoice updated successfully"
      assert html =~ "some updated filename"
    end
  end
end
