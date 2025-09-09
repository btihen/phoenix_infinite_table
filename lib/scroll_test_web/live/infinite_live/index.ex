defmodule ScrollTestWeb.InfiniteLive.Index do
  use ScrollTestWeb, :live_view

  alias ScrollTest.Billing

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Invoices
        <:actions>
          <.button variant="primary" navigate={~p"/invoices/new"}>
            <.icon name="hero-plus" /> New Invoice
          </.button>-
        </:actions>
      </.header>

      <ul
        id="invoices"
        phx-update="stream"
        phx-viewport-top={@page > 1 && JS.push("prev-page", page_loading: true)}
        phx-viewport-bottom={!@end_of_timeline? && JS.push("next-page", page_loading: true)}
        class={[
          if(@end_of_timeline?, do: "pb-10", else: "pb-[calc(200vh)]"),
          if(@page == 1, do: "pt-10", else: "pt-[calc(200vh)]")
        ]}
      >
        <li :for={{id, invoice} <- @streams.invoices} id={id}>
          <.invoice_card invoice={invoice} />
        </li>
      </ul>
      <div :if={@end_of_timeline?} class="mt-5 text-[50px] text-center">
        🎉 You made it to the beginning of time 🎉
      </div>
    </Layouts.app>
    """
  end

  defp invoice_card(assigns) do
    ~H"""
    <div class="border border-gray-100 rounded-lg p-4 mb-2 shadow-sm bg-white">
      <div class="font-bold text-lg">Invoice: {@invoice.id}</div>
      <div class="text-gray-700">Filename: <span class="font-mono">{@invoice.filename}</span></div>
      <div class="text-gray-700">Status: <span class="capitalize">{@invoice.status}</span></div>
      <div class="text-gray-500 text-sm">
        Created: {Calendar.strftime(@invoice.inserted_at, "%Y-%m-%d %H:%M")}
      </div>
    </div>
    """
  end

  defp invoice_row(assigns) do
    ~H"""
    <div class="border border-gray-100 rounded-lg p-2 mb-2 shadow-sm bg-white">
      <div class="flex items-center">
        <div class="flex items-center w-[10%]">
          <.icon name="hero-hashtag" class="w-4 h-4 text-gray-400 mr-2" />
          <span class="font-bold text-lg">{@invoice.id}</span>
        </div>
        <div class="flex items-center w-[30%] justify-center">
          <.icon name="hero-calendar" class="w-4 h-4 text-gray-400 mx-2" />
          <span class="text-gray-500 text-sm">
            {Calendar.strftime(@invoice.inserted_at, "%Y-%m-%d %H:%M")}
          </span>
        </div>
        <div class="flex items-center w-[40%]">
          <.icon name="hero-document-text" class="w-4 h-4 text-gray-400 mr-2" />
          <span class="text-gray-700 font-mono">{@invoice.filename}</span>
        </div>
        <div class="flex items-center flex-1">
          <.icon name="hero-check-circle" class="w-4 h-4 text-gray-400 mr-2" />
          <span class="text-gray-700 capitalize">{@invoice.status}</span>
        </div>
      </div>
    </div>
    """
  end

  defp paginate_invoices(socket, new_page) when new_page >= 1 do
    %{per_page: per_page, page: cur_page} = socket.assigns
    invoices = Billing.paginated_invoices(offset: (new_page - 1) * per_page, limit: per_page)

    {invoices, at, limit} =
      if new_page >= cur_page do
        {invoices, -1, per_page * 3 * -1}
      else
        {Enum.reverse(invoices), 0, per_page * 3}
      end

    case invoices do
      [] ->
        assign(socket, end_of_timeline?: at == -1)

      [_ | _] = invoices ->
        socket
        |> assign(end_of_timeline?: false)
        |> assign(:page, new_page)
        |> stream(:invoices, invoices, at: at, limit: limit)
    end
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Invoices")
     |> assign(page: 1, per_page: 20)
     |> paginate_invoices(1)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    invoice = Billing.get_invoice!(id)
    {:ok, _} = Billing.delete_invoice(invoice)

    {:noreply, stream_delete(socket, :invoices, invoice)}
  end

  def handle_event("next-page", _, socket) do
    IO.inspect(label: "next_page")
    {:noreply, paginate_invoices(socket, socket.assigns.page + 1)}
  end

  def handle_event("prev-page", %{"_overran" => true}, socket) do
    IO.inspect(label: "prev-page overran")
    {:noreply, paginate_invoices(socket, 1)}
  end

  def handle_event("prev-page", _, socket) do
    IO.inspect(label: "prev_page")

    if socket.assigns.page > 1 do
      {:noreply, paginate_invoices(socket, socket.assigns.page - 1)}
    else
      {:noreply, socket}
    end
  end
end
