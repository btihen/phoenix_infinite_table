defmodule ScrollTestWeb.PageController do
  use ScrollTestWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
