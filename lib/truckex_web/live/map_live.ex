defmodule TruckexWeb.MapLive do
  use TruckexWeb, :live_view

  alias Truckex.Delivery.TravelStore

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      # Subscribe to truck position updates
      Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

      # Load initial positions from store
      initial_positions = load_recent_positions()

      socket =
        socket
        |> assign(:vehicles, %{})
        |> assign(:total_events, length(initial_positions))
        |> push_event("load-positions", %{positions: initial_positions})

      {:ok, socket}
    else
      {:ok, assign(socket, vehicles: %{}, total_events: 0)}
    end
  end

  @impl true
  def handle_event("start_simulator", _params, socket) do
    # Generate unique IDs
    travel_id = "travel-#{generate_id()}"
    vehicle_id = "truck-#{generate_id()}"
    driver_id = "driver-#{generate_id()}"

    # Start the simulator
    case Truckex.start_simulator(travel_id, vehicle_id, driver_id) do
      {:ok, _pid} ->
        socket =
          socket
          |> put_flash(:info, "Started #{vehicle_id} on #{travel_id}")

        {:noreply, socket}

      {:error, reason} ->
        socket =
          socket
          |> put_flash(:error, "Failed to start simulator: #{inspect(reason)}")

        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("reset_session", _params, socket) do
    # Clear all stored events
    :ok = TravelStore.clear()

    socket =
      socket
      |> assign(:vehicles, %{})
      |> assign(:total_events, 0)
      |> push_event("clear-map", %{})
      |> put_flash(:info, "Session reset - all vehicles cleared")

    {:noreply, socket}
  end

  @impl true
  def handle_event("focus_vehicle", %{"vehicle_id" => vehicle_id}, socket) do
    case Map.get(socket.assigns.vehicles, vehicle_id) do
      nil ->
        {:noreply, socket}

      vehicle ->
        socket =
          socket
          |> push_event("focus-vehicle", %{
            vehicle_id: vehicle_id,
            latitude: vehicle.latitude,
            longitude: vehicle.longitude
          })

        {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:position_update, event}, socket) do
    # Update vehicles map
    vehicles = Map.put(socket.assigns.vehicles, event.vehicle_id, event)

    socket =
      socket
      |> assign(:vehicles, vehicles)
      |> assign(:total_events, socket.assigns.total_events + 1)
      |> push_event("update-position", format_position(event))

    {:noreply, socket}
  end

  defp generate_id do
    :rand.uniform(9999)
  end

  defp load_recent_positions do
    TravelStore.all()
    |> Enum.group_by(& &1.vehicle_id)
    |> Enum.map(fn {_vehicle_id, positions} ->
      # Get the most recent position for each vehicle
      List.first(positions)
    end)
    |> Enum.map(&format_position/1)
  end

  defp format_position(event) do
    %{
      vehicle_id: event.vehicle_id,
      driver_id: event.driver_id,
      travel_id: event.travel_id,
      latitude: event.latitude,
      longitude: event.longitude,
      speed: event.speed || 0,
      timestamp: event.timestamp
    }
  end

  # Template helpers

  def format_speed(nil), do: "0"
  def format_speed(speed), do: speed |> Float.round(1) |> to_string()

  def format_time(%DateTime{} = datetime) do
    datetime
    |> DateTime.to_time()
    |> Time.to_string()
    |> String.slice(0..7)
  end

  def format_time(_), do: "N/A"
end
