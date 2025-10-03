defmodule TruckexWeb.TravelController do
  use TruckexWeb, :controller

  def register(conn, %{travel_id: travel_id}) do
    case Truckex.check_travel_register(travel_id) do
      :ok ->
        Truckex.register_travel()

        send_resp(conn, 201)

      {:error, any} ->
        send_resp(conn, 401, any)
    end
  end
end
