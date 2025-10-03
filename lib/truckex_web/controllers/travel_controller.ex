defmodule TruckexWeb.TravelController do
  use TruckexWeb, :controller

  alias TruckexWeb.TravelController.Input

  def register(conn, params) do
    travel_id = params["travel_id"]

    with {:ok, validated_params} <- Input.validate(params),
         {:ok, event} <- Truckex.register_travel(travel_id, validated_params) do
      conn
      |> put_status(:created)
      |> json(%{
        success: true,
        event_id: event.id,
        message: "Position registered successfully"
      })
    else
      {:error, errors} when is_map(errors) ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          success: false,
          errors: errors
        })

      {:error, reason} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          success: false,
          error: reason
        })
    end
  end
end
