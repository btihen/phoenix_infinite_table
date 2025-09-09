defmodule ScrollTestWeb.TableLive.Index do
  use ScrollTestWeb, :live_view

  alias ScrollTest.Billing

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Invoices (Table View)
        <:actions>
          <.button variant="primary" navigate={~p"/invoices/new"}>
            <.icon name="hero-plus" /> New Invoice
          </.button>
        </:actions>
      </.header>

      <button phx-click={JS.push("prev-page", value: %{"_overran" => true}, page_loading: true)}>
        First Page
      </button>
      <button
        phx-click="prev-page"
        class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
      >
        Zurück
      </button>
      <button phx-click="next-page">Next Page</button>
      <%!-- <div class="overflow-hidden shadow ring-1 ring-black ring-opacity-5 md:rounded-lg"> --%>
      <table>
        <thead class="bg-gray-50 sticky top-0 z-10">
          <tr>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Invoice ID
            </th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Filename
            </th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Status
            </th>
            <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Created
            </th>
            <th class="relative px-6 py-3">
              <span class="sr-only">Actions</span>
            </th>
          </tr>
        </thead>
        <tbody
          id="invoices"
          phx-update="stream"
          phx-viewport-top={@page > 1 && JS.push("prev-page", page_loading: true)}
          phx-viewport-bottom={!@end_of_timeline? && JS.push("next-page", page_loading: true)}
          class={[
            "bg-white divide-y divide-gray-200",
            if(@end_of_timeline?, do: "pb-10", else: "pb-[calc(200vh)]"),
            if(@page == 1, do: "pt-10", else: "pt-[calc(200vh)]")
          ]}
        >
          <tr :for={{id, invoice} <- @streams.invoices} id={id} class="hover:bg-gray-50">
            <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
              {invoice.id}
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500 font-mono">
              {invoice.filename}
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
              <span class="capitalize">{invoice.status}</span>
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
              {Calendar.strftime(invoice.inserted_at, "%Y-%m-%d %H:%M")}
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
              <.link
                phx-click={JS.push("delete", value: %{id: invoice.id}) |> hide("##{id}")}
                data-confirm="Are you sure?"
                class="text-red-600 hover:text-red-900"
              >
                Delete
              </.link>
            </td>
          </tr>
        </tbody>
      </table>
      <%!-- </div> --%>

      <div :if={@end_of_timeline?} class="mt-5 text-[50px] text-center">
        🎉 You made it to the beginning of time 🎉
      </div>
    </Layouts.app>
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
     |> assign(:page_title, "Listing Invoices - Table")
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
    IO.inspect(socket.assigns.page, label: "next_page")
    {:noreply, paginate_invoices(socket, socket.assigns.page + 1)}
  end

  def handle_event("prev-page", %{"_overran" => true}, socket) do
    IO.inspect(socket.assigns.page, label: "prev-page overran")
    {:noreply, paginate_invoices(socket, 1)}
  end

  def handle_event("prev-page", _, socket) do
    IO.inspect(socket.assigns.page, label: "prev_page")

    if socket.assigns.page > 1 do
      {:noreply, paginate_invoices(socket, socket.assigns.page - 1)}
    else
      {:noreply, socket}
    end
  end
end
