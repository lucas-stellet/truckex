defmodule Truckex.UseCase.RegisterTravel do
  @moduledoc """
  Use case for registering truck travel positions.
  Sends events to GenStage producer for async processing.
  """

  alias Truckex.Delivery.TravelProducer

  def call(travel_id, params) do
    event = build_event(travel_id, params)
    :ok = TravelProducer.push(event)
    {:ok, event}
  end

  defp build_event(travel_id, params) do
    %{
      id: Ecto.UUID.generate(),
      travel_id: travel_id,
      vehicle_id: params.vehicle_id,
      driver_id: params.driver_id,
      latitude: params.latitude,
      longitude: params.longitude,
      speed: params.speed,
      timestamp: parse_timestamp(params.timestamp),
      inserted_at: DateTime.utc_now()
    }
  end

  defp parse_timestamp(nil), do: DateTime.utc_now()

  defp parse_timestamp(timestamp) when is_binary(timestamp) do
    case DateTime.from_iso8601(timestamp) do
      {:ok, datetime, _offset} -> datetime
      {:error, _} -> DateTime.utc_now()
    end
  end

  defp parse_timestamp(%DateTime{} = datetime), do: datetime
end
