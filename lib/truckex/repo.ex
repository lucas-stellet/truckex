defmodule Truckex.Repo do
  use Ecto.Repo,
    otp_app: :truckex,
    adapter: Ecto.Adapters.Postgres
end
