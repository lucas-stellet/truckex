defmodule Truckex.Simulator.VehicleSimulator do
  @moduledoc """
  GenServer that simulates a vehicle traveling through Baton Rouge, Louisiana.
  Sends GPS positions periodically to the travel events endpoint.
  """

  use GenServer
  require Logger

  alias Truckex.Simulator.Routes

  @default_interval :timer.seconds(5)
  @base_url "http://localhost:4000"

  defmodule State do
    @moduledoc false
    defstruct [
      :travel_id,
      :vehicle_id,
      :driver_id,
      :interval,
      :current_index,
      :route,
      :last_position,
      :start_time
    ]
  end

  # Client API

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts)
  end

  @doc """
  Starts a vehicle simulator with the given configuration.

  Each simulator randomly selects one of 10 predefined routes through Baton Rouge
  that follow actual streets and highways.

  ## Options
    * `:travel_id` - Required. The travel ID for this simulation
    * `:vehicle_id` - Required. The vehicle identifier
    * `:driver_id` - Required. The driver identifier
    * `:interval` - Optional. Milliseconds between position updates (default: 5 seconds)
    * `:route` - Optional. Custom route coordinates (default: random route from 10 available routes)
  """
  def start_simulator(opts) do
    start_link(opts)
  end

  # Server Callbacks

  @impl true
  def init(opts) do
    travel_id = Keyword.fetch!(opts, :travel_id)
    vehicle_id = Keyword.fetch!(opts, :vehicle_id)
    driver_id = Keyword.fetch!(opts, :driver_id)
    interval = Keyword.get(opts, :interval, @default_interval)
    route = Keyword.get(opts, :route, Routes.random_route())

    state = %State{
      travel_id: travel_id,
      vehicle_id: vehicle_id,
      driver_id: driver_id,
      interval: interval,
      current_index: 0,
      route: route,
      last_position: nil,
      start_time: DateTime.utc_now()
    }

    Logger.info("""
    Starting vehicle simulator:
      Travel ID: #{travel_id}
      Vehicle ID: #{vehicle_id}
      Driver ID: #{driver_id}
      Route points: #{length(route)}
      Interval: #{interval}ms
      Estimated duration: #{estimate_duration(length(route), interval)}
    """)

    # Send first position immediately
    send(self(), :send_position)

    {:ok, state}
  end

  @impl true
  def handle_info(:send_position, state) do
    if state.current_index < length(state.route) do
      {lat, lon} = Enum.at(state.route, state.current_index)

      speed = calculate_speed(state.last_position, {lat, lon}, state.interval)

      case send_position(state, lat, lon, speed) do
        :ok ->
          Logger.info(
            "[#{state.vehicle_id}] Position #{state.current_index + 1}/#{length(state.route)}: " <>
              "lat=#{lat}, lon=#{lon}, speed=#{Float.round(speed, 1)} km/h"
          )

          # Schedule next position
          Process.send_after(self(), :send_position, state.interval)

          {:noreply,
           %{
             state
             | current_index: state.current_index + 1,
               last_position: {lat, lon, DateTime.utc_now()}
           }}

        {:error, reason} ->
          Logger.error("[#{state.vehicle_id}] Failed to send position: #{inspect(reason)}")
          # Retry after interval
          Process.send_after(self(), :send_position, state.interval)
          {:noreply, state}
      end
    else
      elapsed = DateTime.diff(DateTime.utc_now(), state.start_time, :second)

      Logger.info("""
      [#{state.vehicle_id}] Simulation completed!
        Total points: #{length(state.route)}
        Duration: #{format_duration(elapsed)}
      """)

      {:stop, :normal, state}
    end
  end

  # Private Functions

  defp send_position(state, lat, lon, speed) do
    url = "#{@base_url}/travel/events/#{state.travel_id}"

    body = %{
      vehicle_id: state.vehicle_id,
      driver_id: state.driver_id,
      latitude: lat,
      longitude: lon,
      speed: speed,
      timestamp: DateTime.utc_now() |> DateTime.to_iso8601()
    }

    case Req.post(url, json: body) do
      {:ok, %{status: status}} when status in 200..299 ->
        :ok

      {:ok, %{status: status, body: body}} ->
        {:error, "HTTP #{status}: #{inspect(body)}"}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp calculate_speed(nil, _current_position, _interval), do: 0.0

  defp calculate_speed({prev_lat, prev_lon, prev_time}, {curr_lat, curr_lon}, _interval) do
    distance_km = haversine_distance(prev_lat, prev_lon, curr_lat, curr_lon)
    time_diff_hours = DateTime.diff(DateTime.utc_now(), prev_time, :second) / 3600.0

    if time_diff_hours > 0 do
      distance_km / time_diff_hours
    else
      0.0
    end
  end

  # Haversine formula to calculate distance between two GPS coordinates
  defp haversine_distance(lat1, lon1, lat2, lon2) do
    r = 6371.0  # Earth's radius in kilometers

    dlat = degrees_to_radians(lat2 - lat1)
    dlon = degrees_to_radians(lon2 - lon1)

    a =
      :math.sin(dlat / 2) * :math.sin(dlat / 2) +
        :math.cos(degrees_to_radians(lat1)) * :math.cos(degrees_to_radians(lat2)) *
          :math.sin(dlon / 2) * :math.sin(dlon / 2)

    c = 2 * :math.atan2(:math.sqrt(a), :math.sqrt(1 - a))

    r * c
  end

  defp degrees_to_radians(degrees), do: degrees * :math.pi() / 180.0

  defp estimate_duration(num_points, interval_ms) do
    total_seconds = num_points * (interval_ms / 1000)
    format_duration(round(total_seconds))
  end

  defp format_duration(seconds) when seconds < 60, do: "#{seconds}s"

  defp format_duration(seconds) do
    minutes = div(seconds, 60)
    remaining_seconds = rem(seconds, 60)

    if remaining_seconds > 0 do
      "#{minutes}m #{remaining_seconds}s"
    else
      "#{minutes}m"
    end
  end
end
