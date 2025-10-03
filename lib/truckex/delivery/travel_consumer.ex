defmodule Truckex.Delivery.TravelConsumer do
  @moduledoc """
  GenStage Consumer that processes travel position events.
  Stores events and broadcasts via PubSub after processing.
  """

  use GenStage

  alias Truckex.Delivery.TravelStore

  @pubsub Truckex.PubSub
  @topic "truck_positions"

  def start_link(_opts) do
    GenStage.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    {:consumer, :ok, subscribe_to: [Truckex.Delivery.TravelProducer]}
  end

  @impl true
  def handle_events(events, _from, state) do
    Enum.each(events, &process_event/1)
    {:noreply, [], state}
  end

  defp process_event(event) do
    :ok = TravelStore.store(event)
    :ok = broadcast(event)
  end

  defp broadcast(event) do
    Phoenix.PubSub.broadcast(@pubsub, @topic, {:position_update, event})
  end
end
