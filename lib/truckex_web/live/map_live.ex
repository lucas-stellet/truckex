defmodule TruckexWeb.MapLive do
  use TruckexWeb, :live_view

  alias Truckex.Delivery.TravelStore
  alias Truckex.Simulator.SimulatorRegistry
  alias Phoenix.LiveView.AsyncResult

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:total_events, 0)
      |> assign(:active_vehicles, 0)
      |> assign(:known_vehicles, MapSet.new())
      |> assign(:event_log_open, false)
      |> assign(:connected, false)
      |> stream_configure(:vehicles, dom_id: &"vehicle-#{&1.vehicle_id}")
      |> stream(:vehicles, [])
      |> stream_configure(:event_log, dom_id: fn event -> "event-#{event.id}" end)
      |> stream(:event_log, [])
      |> assign(:initial_load, AsyncResult.loading())

    if connected?(socket) do
      # Subscribe to truck position updates
      Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

      # Load initial data asynchronously
      socket =
        socket
        |> assign(:connected, true)
        |> assign_async(:initial_load, fn ->
          initial_positions = load_recent_positions()
          total_events = TravelStore.all() |> length()

          {:ok, %{initial_load: %{positions: initial_positions, total: total_events}}}
        end)

      {:ok, socket}
    else
      {:ok, socket}
    end
  end

  @impl true
  def handle_async(:initial_load, {:ok, %{initial_load: %{positions: positions, total: total}}}, socket) do
    # Track known vehicles
    vehicle_ids = MapSet.new(positions, & &1.vehicle_id)
    active_vehicles = MapSet.size(vehicle_ids)

    # Stream all initial vehicles
    socket =
      socket
      |> assign(:total_events, total)
      |> assign(:active_vehicles, active_vehicles)
      |> assign(:known_vehicles, vehicle_ids)
      |> stream(:vehicles, positions, reset: true)

    # Send positions to JavaScript for map rendering
    formatted_positions = Enum.map(positions, &format_position/1)

    socket =
      socket
      |> push_event("load-positions", %{positions: formatted_positions})

    {:noreply, socket}
  end

  @impl true
  def handle_async(:initial_load, {:exit, reason}, socket) do
    {:noreply, put_flash(socket, :error, "Failed to load initial data: #{inspect(reason)}")}
  end

  @impl true
  def handle_event("start_simulator", _params, socket) do
    # Generate unique IDs
    travel_id = "travel-#{generate_id()}"
    vehicle_id = "truck-#{generate_id()}"
    driver_id = "driver-#{generate_id()}"

    # Start the simulator
    case Truckex.start_simulator(travel_id, vehicle_id, driver_id) do
      {:ok, pid} ->
        # Register the simulator so we can stop it later
        SimulatorRegistry.register(pid, vehicle_id)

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
    # Stop all active simulators
    SimulatorRegistry.stop_all()

    # Clear all stored events
    :ok = TravelStore.clear()

    # Page will reload via onclick handler in template
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_event_log", _params, socket) do
    {:noreply, assign(socket, :event_log_open, !socket.assigns.event_log_open)}
  end

  @impl true
  def handle_event("focus_vehicle", %{"vehicle_id" => vehicle_id}, socket) do
    # Find most recent event for this vehicle from store
    vehicle =
      TravelStore.all()
      |> Enum.filter(&(&1.vehicle_id == vehicle_id))
      |> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})
      |> List.first()

    case vehicle do
      nil ->
        {:noreply, socket}

      vehicle ->
        # Calculate centering parameters
        # Sidebar width is 320px (20rem), we want to offset by half of it
        sidebar_width_px = 320
        offset_x = div(sidebar_width_px, 2)

        socket =
          socket
          |> push_event("focus-vehicle", %{
            vehicle_id: vehicle_id,
            latitude: vehicle.latitude,
            longitude: vehicle.longitude,
            zoom: 16,
            offset_x: offset_x,
            offset_y: 0,
            animate: true
          })

        {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:position_update, event}, socket) do
    # Check if this is a new vehicle
    is_new_vehicle = not MapSet.member?(socket.assigns.known_vehicles, event.vehicle_id)

    # Create log entry for event
    log_entry = Map.put(event, :description, format_event_description(event, is_new_vehicle))

    socket =
      socket
      |> stream_insert(:vehicles, event, at: 0)
      |> stream_insert(:event_log, log_entry, at: 0, limit: 50)
      |> assign(:total_events, socket.assigns.total_events + 1)
      |> then(fn socket ->
        if is_new_vehicle do
          socket
          |> assign(:known_vehicles, MapSet.put(socket.assigns.known_vehicles, event.vehicle_id))
          |> assign(:active_vehicles, socket.assigns.active_vehicles + 1)
        else
          socket
        end
      end)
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

  defp format_event_description(event, is_new_vehicle) do
    speed = Float.round(event.speed || 0, 1)
    coords = "#{Float.round(event.latitude, 4)}, #{Float.round(event.longitude, 4)}"

    if is_new_vehicle do
      "🆕 New vehicle #{event.vehicle_id} started journey on #{event.travel_id} (Driver: #{event.driver_id}) at #{coords}"
    else
      "📍 #{event.vehicle_id} updated position: #{coords} traveling at #{speed} km/h"
    end
  end
end
