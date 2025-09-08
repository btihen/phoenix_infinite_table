defmodule ScrollTest.Repo do
  use Ecto.Repo,
    otp_app: :scroll_test,
    adapter: Ecto.Adapters.Postgres
end
