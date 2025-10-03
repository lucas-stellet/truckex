defmodule Truckex.Delivery.TravelStore do
  @moduledoc """
  In-memory storage for travel position events using Agent.
  """

  use Agent

  def start_link(_opts) do
    Agent.start_link(fn -> %{} end, name: __MODULE__)
  end

  @doc """
  Stores a travel event in memory.
  Events are indexed by travel_id, with each travel_id containing a list of events.
  """
  def store(event) do
    Agent.update(__MODULE__, fn state ->
      travel_events = Map.get(state, event.travel_id, [])
      Map.put(state, event.travel_id, [event | travel_events])
    end)

    :ok
  end

  @doc """
  Retrieves all events for a given travel_id.
  Returns events in reverse chronological order (newest first).
  """
  def get(travel_id) do
    Agent.get(__MODULE__, fn state ->
      Map.get(state, travel_id, [])
    end)
  end

  @doc """
  Retrieves all events from all travels.
  """
  def all do
    Agent.get(__MODULE__, fn state ->
      state
      |> Map.values()
      |> List.flatten()
      |> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})
    end)
  end

  @doc """
  Clears all stored events.
  """
  def clear do
    Agent.update(__MODULE__, fn _state -> %{} end)
    :ok
  end
end
