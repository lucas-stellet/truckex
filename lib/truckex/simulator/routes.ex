defmodule Truckex.Simulator.Routes do
  @moduledoc """
  Routes through Baton Rouge using OSRM (Open Source Routing Machine).
  Generates realistic routes that follow actual streets and consider traffic rules.
  """

  require Logger

  @osrm_base_url "http://router.project-osrm.org/route/v1/driving"

  @doc """
  Returns a random route from the available routes.
  """
  def random_route do
    route_index = Enum.random(1..10)
    get_route(route_index)
  end

  @doc """
  Gets a specific route by index (1-10).
  """
  def get_route(index) when index in 1..10 do
    waypoints = get_waypoints(index)

    case fetch_osrm_route(waypoints) do
      {:ok, [_ | _] = route} ->
        Logger.info("Route #{index} loaded from OSRM with #{length(route)} points")
        route

      {:error, reason} ->
        Logger.warning("OSRM failed for route #{index}: #{inspect(reason)}, using fallback")
        fallback_route(index)
    end
  end

  @doc """
  Gets the waypoints for a specific route index (for debugging).
  """
  def get_waypoints(index) when index in 1..10, do: do_get_waypoints(index)

  @doc """
  Gets the fallback route for a specific route index (for debugging/testing).
  """
  def fallback_route(index) when index in 1..10, do: do_fallback_route(index)

  # Define waypoints for each route (origin, intermediate points, destination)
  defp do_get_waypoints(1), do: [
    # Downtown Loop: State Capitol → North Blvd → 19th St → Government St → back
    {30.4515, -91.1871}, # State Capitol
    {30.4540, -91.1840}, # North Blvd
    {30.4510, -91.1834}, # 19th St
    {30.4515, -91.1871}  # Back to start
  ]

  defp do_get_waypoints(2), do: [
    # LSU Campus: Highland Rd → Nicholson → Stadium → Dalrymple → back
    {30.4145, -91.1750}, # Highland entrance
    {30.4100, -91.1738}, # Nicholson south
    {30.4097, -91.1765}, # Stadium Dr
    {30.4145, -91.1750}  # Back
  ]

  defp do_get_waypoints(3), do: [
    # Government Street Corridor: Downtown to LSU area
    {30.4515, -91.1871}, # Downtown
    {30.4515, -91.1750}, # Near LSU
    {30.4510, -91.1750}, # Return path
    {30.4515, -91.1871}  # Back
  ]

  defp do_get_waypoints(4), do: [
    # Florida Boulevard
    {30.4580, -91.1900}, # West Florida
    {30.4580, -91.1820}, # East Florida
    {30.4560, -91.1820}, # South turn
    {30.4580, -91.1900}  # Back
  ]

  defp do_get_waypoints(5), do: [
    # Perkins Road
    {30.3900, -91.1450}, # South Perkins
    {30.3980, -91.1450}, # North Perkins
    {30.3980, -91.1435}, # Parallel return
    {30.3900, -91.1450}  # Back
  ]

  defp do_get_waypoints(6), do: [
    # Highland Road
    {30.4145, -91.1750}, # North Highland
    {30.4065, -91.1710}, # South Highland
    {30.4065, -91.1720}, # Return path
    {30.4145, -91.1750}  # Back
  ]

  defp do_get_waypoints(7), do: [
    # Nicholson Drive
    {30.4200, -91.1785}, # North Nicholson
    {30.4120, -91.1785}, # South Nicholson
    {30.4120, -91.1775}, # Return
    {30.4200, -91.1785}  # Back
  ]

  defp do_get_waypoints(8), do: [
    # College Drive
    {30.4050, -91.1500}, # West College
    {30.4050, -91.1440}, # East College
    {30.4031, -91.1440}, # South
    {30.4050, -91.1500}  # Back
  ]

  defp do_get_waypoints(9), do: [
    # Airline Highway
    {30.4700, -91.1400}, # North Airline
    {30.4630, -91.1365}, # South Airline
    {30.4630, -91.1375}, # Return
    {30.4700, -91.1400}  # Back
  ]

  defp do_get_waypoints(10), do: [
    # Acadian Thruway
    {30.3700, -91.1200}, # South Acadian
    {30.3780, -91.1200}, # North Acadian
    {30.3780, -91.1190}, # Return
    {30.3700, -91.1200}  # Back
  ]

  # Fetch route from OSRM API
  defp fetch_osrm_route(waypoints) do
    # Build coordinates string: lon1,lat1;lon2,lat2;...
    coords_string =
      waypoints
      |> Enum.map(fn {lat, lon} -> "#{lon},#{lat}" end)
      |> Enum.join(";")

    url = "#{@osrm_base_url}/#{coords_string}?overview=full&geometries=geojson"

    case Req.get(url, receive_timeout: 10_000) do
      {:ok, %{status: 200, body: %{"routes" => [route | _]}}} ->
        coordinates =
          route["geometry"]["coordinates"]
          |> Enum.map(fn [lon, lat] -> {lat, lon} end)

        {:ok, coordinates}

      {:ok, %{status: status}} ->
        {:error, "HTTP #{status}"}

      {:error, reason} ->
        {:error, reason}
    end
  rescue
    error ->
      {:error, error}
  end

  # Fallback routes (simplified) in case OSRM fails
  defp do_fallback_route(1) do
    [
      {30.4515, -91.1871}, {30.4530, -91.1871}, {30.4540, -91.1860},
      {30.4540, -91.1840}, {30.4530, -91.1834}, {30.4510, -91.1834},
      {30.4510, -91.1860}, {30.4515, -91.1871}
    ]
  end

  defp do_fallback_route(2) do
    [
      {30.4145, -91.1750}, {30.4120, -91.1738}, {30.4097, -91.1765},
      {30.4130, -91.1769}, {30.4145, -91.1750}
    ]
  end

  defp do_fallback_route(3) do
    [
      {30.4515, -91.1871}, {30.4515, -91.1810}, {30.4515, -91.1750},
      {30.4510, -91.1750}, {30.4510, -91.1810}, {30.4515, -91.1871}
    ]
  end

  defp do_fallback_route(4) do
    [
      {30.4580, -91.1900}, {30.4580, -91.1850}, {30.4580, -91.1820},
      {30.4560, -91.1820}, {30.4560, -91.1900}, {30.4580, -91.1900}
    ]
  end

  defp do_fallback_route(5) do
    [
      {30.3900, -91.1450}, {30.3940, -91.1450}, {30.3980, -91.1450},
      {30.3980, -91.1435}, {30.3940, -91.1435}, {30.3900, -91.1450}
    ]
  end

  defp do_fallback_route(6) do
    [
      {30.4145, -91.1750}, {30.4105, -91.1730}, {30.4065, -91.1710},
      {30.4065, -91.1720}, {30.4105, -91.1740}, {30.4145, -91.1750}
    ]
  end

  defp do_fallback_route(7) do
    [
      {30.4200, -91.1785}, {30.4160, -91.1785}, {30.4120, -91.1785},
      {30.4120, -91.1775}, {30.4160, -91.1775}, {30.4200, -91.1785}
    ]
  end

  defp do_fallback_route(8) do
    [
      {30.4050, -91.1500}, {30.4050, -91.1470}, {30.4050, -91.1440},
      {30.4031, -91.1440}, {30.4031, -91.1470}, {30.4050, -91.1500}
    ]
  end

  defp do_fallback_route(9) do
    [
      {30.4700, -91.1400}, {30.4665, -91.1383}, {30.4630, -91.1365},
      {30.4630, -91.1375}, {30.4665, -91.1391}, {30.4700, -91.1400}
    ]
  end

  defp do_fallback_route(10) do
    [
      {30.3700, -91.1200}, {30.3740, -91.1200}, {30.3780, -91.1200},
      {30.3780, -91.1190}, {30.3740, -91.1190}, {30.3700, -91.1200}
    ]
  end
end
