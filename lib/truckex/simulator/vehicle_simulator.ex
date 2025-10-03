defmodule Truckex.Simulator.VehicleSimulator do
  @moduledoc """
  GenServer that simulates a vehicle traveling through Baton Rouge, Louisiana.
  Sends GPS positions periodically to the travel events endpoint.
  """

  use GenServer
  require Logger

  @default_interval :timer.seconds(5)
  @base_url "http://localhost:4000"

  # Baton Rouge detailed route: ~10-15 minute journey through the city
  # Downtown → Government St → LSU → Highland Rd → I-10 → Mall of LA → Return
  @route [
    # Starting at State Capitol - Downtown Baton Rouge
    {30.4515, -91.1871},
    {30.4518, -91.1869},
    {30.4521, -91.1867},
    {30.4524, -91.1865},
    {30.4527, -91.1863},
    {30.4530, -91.1861},
    # Government Street heading west
    {30.4533, -91.1859},
    {30.4536, -91.1857},
    {30.4539, -91.1855},
    {30.4542, -91.1853},
    {30.4545, -91.1851},
    {30.4548, -91.1849},
    {30.4551, -91.1847},
    {30.4554, -91.1845},
    {30.4557, -91.1843},
    {30.4560, -91.1841},
    # Turning towards LSU area
    {30.4560, -91.1839},
    {30.4558, -91.1837},
    {30.4556, -91.1835},
    {30.4554, -91.1833},
    {30.4552, -91.1831},
    {30.4550, -91.1829},
    {30.4545, -91.1827},
    {30.4540, -91.1825},
    {30.4535, -91.1823},
    {30.4530, -91.1821},
    {30.4525, -91.1819},
    {30.4520, -91.1817},
    {30.4515, -91.1815},
    {30.4510, -91.1813},
    # Continuing south towards LSU
    {30.4505, -91.1811},
    {30.4500, -91.1809},
    {30.4495, -91.1807},
    {30.4490, -91.1805},
    {30.4485, -91.1803},
    {30.4480, -91.1801},
    {30.4470, -91.1799},
    {30.4460, -91.1797},
    {30.4450, -91.1795},
    {30.4440, -91.1793},
    {30.4430, -91.1791},
    {30.4420, -91.1789},
    {30.4410, -91.1787},
    {30.4400, -91.1785},
    {30.4390, -91.1783},
    {30.4380, -91.1781},
    # Approaching LSU Campus
    {30.4370, -91.1779},
    {30.4360, -91.1777},
    {30.4350, -91.1775},
    {30.4340, -91.1773},
    {30.4330, -91.1771},
    {30.4320, -91.1769},
    {30.4310, -91.1767},
    {30.4300, -91.1765},
    {30.4290, -91.1763},
    {30.4280, -91.1761},
    # Through LSU Campus
    {30.4270, -91.1759},
    {30.4260, -91.1757},
    {30.4250, -91.1755},
    {30.4240, -91.1753},
    {30.4230, -91.1751},
    {30.4220, -91.1749},
    {30.4210, -91.1747},
    {30.4200, -91.1745},
    {30.4190, -91.1740},
    {30.4180, -91.1735},
    # Highland Road heading east
    {30.4175, -91.1725},
    {30.4170, -91.1715},
    {30.4165, -91.1705},
    {30.4160, -91.1695},
    {30.4155, -91.1685},
    {30.4150, -91.1675},
    {30.4145, -91.1665},
    {30.4140, -91.1655},
    {30.4135, -91.1645},
    {30.4130, -91.1635},
    {30.4125, -91.1625},
    {30.4120, -91.1615},
    {30.4115, -91.1605},
    {30.4110, -91.1595},
    # Turning onto I-10 East
    {30.4115, -91.1580},
    {30.4120, -91.1560},
    {30.4125, -91.1540},
    {30.4135, -91.1520},
    {30.4145, -91.1500},
    {30.4155, -91.1480},
    {30.4165, -91.1460},
    {30.4175, -91.1440},
    {30.4185, -91.1420},
    {30.4195, -91.1400},
    # I-10 East towards Airline Highway
    {30.4205, -91.1380},
    {30.4215, -91.1360},
    {30.4225, -91.1340},
    {30.4235, -91.1320},
    {30.4245, -91.1300},
    {30.4255, -91.1280},
    {30.4265, -91.1260},
    {30.4275, -91.1240},
    {30.4285, -91.1220},
    {30.4295, -91.1200},
    {30.4305, -91.1180},
    {30.4315, -91.1160},
    # Continuing I-10 East
    {30.4325, -91.1140},
    {30.4335, -91.1120},
    {30.4340, -91.1100},
    {30.4345, -91.1080},
    {30.4350, -91.1060},
    {30.4355, -91.1040},
    {30.4360, -91.1020},
    {30.4365, -91.1000},
    {30.4370, -91.0980},
    {30.4375, -91.0960},
    {30.4380, -91.0940},
    # Approaching Mall of Louisiana area
    {30.4380, -91.0920},
    {30.4375, -91.0900},
    {30.4370, -91.0880},
    {30.4365, -91.0860},
    {30.4360, -91.0840},
    {30.4350, -91.0820},
    {30.4340, -91.0800},
    {30.4330, -91.0780},
    {30.4320, -91.0760},
    {30.4310, -91.0740},
    {30.4300, -91.0720},
    {30.4290, -91.0700},
    # Return trip - I-10 West
    {30.4300, -91.0720},
    {30.4310, -91.0740},
    {30.4320, -91.0760},
    {30.4330, -91.0780},
    {30.4340, -91.0800},
    {30.4350, -91.0820},
    {30.4360, -91.0850},
    {30.4370, -91.0880},
    {30.4380, -91.0910},
    {30.4390, -91.0940},
    {30.4395, -91.0970},
    {30.4400, -91.1000},
    {30.4405, -91.1030},
    {30.4410, -91.1060},
    {30.4415, -91.1090},
    {30.4420, -91.1120},
    {30.4425, -91.1150},
    {30.4430, -91.1180},
    {30.4435, -91.1210},
    {30.4440, -91.1240},
    # Heading back downtown
    {30.4445, -91.1270},
    {30.4450, -91.1300},
    {30.4455, -91.1330},
    {30.4460, -91.1360},
    {30.4465, -91.1390},
    {30.4470, -91.1420},
    {30.4475, -91.1450},
    {30.4480, -91.1480},
    {30.4485, -91.1510},
    {30.4490, -91.1540},
    {30.4493, -91.1570},
    {30.4496, -91.1600},
    {30.4499, -91.1630},
    {30.4502, -91.1660},
    {30.4505, -91.1690},
    {30.4508, -91.1720},
    {30.4510, -91.1750},
    {30.4512, -91.1780},
    {30.4513, -91.1800},
    {30.4514, -91.1820},
    # Arriving back at State Capitol
    {30.4515, -91.1840},
    {30.4515, -91.1855},
    {30.4515, -91.1871}
  ]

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

  ## Options
    * `:travel_id` - Required. The travel ID for this simulation
    * `:vehicle_id` - Required. The vehicle identifier
    * `:driver_id` - Required. The driver identifier
    * `:interval` - Optional. Milliseconds between position updates (default: 5 seconds)
    * `:route` - Optional. Custom route coordinates (default: 173-point Baton Rouge route)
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
    route = Keyword.get(opts, :route, @route)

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
