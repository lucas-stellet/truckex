# 🚗 Vehicle Simulator

The vehicle simulator allows you to test the real-time tracking system without needing actual GPS devices or external data sources.

## How It Works

The `VehicleSimulator` is a GenServer that:
- Simulates a truck traveling through Baton Rouge, Louisiana
- Sends GPS positions every 5 seconds (configurable)
- Automatically calculates speed between points using the Haversine formula
- **Calls `Truckex.register_travel/2` directly** (no HTTP overhead)
- Selects routes randomly from 10 predefined routes

## Architecture

```
VehicleSimulator (GenServer)
    │
    │ Registers itself
    ↓
SimulatorRegistry (GenServer)
    │
    │ Tracks active simulators
    │ Auto-cleanup on process termination
    │
VehicleSimulator
    │
    │ Every 5 seconds (configurable)
    ↓
Truckex.register_travel/2
    │
    │ Direct function call
    ↓
RegisterTravel Use Case
    │
    ↓
TravelProducer (GenStage)
    │
    ↓
TravelConsumer (GenStage)
    │
    ├──→ TravelStore (stores in memory)
    └──→ PubSub broadcast
         │
         ↓
    LiveView updates map
```

**Key Components:**

- **SimulatorRegistry**: Tracks all active simulator processes, allows stopping them all at once
- **VehicleSimulator**: GenServer that sends positions periodically
- **Direct Function Calls**: No HTTP overhead, faster and more reliable

**Benefits:**
- ✅ **Faster** - No HTTP serialization/deserialization
- ✅ **Simpler** - Less code, fewer moving parts
- ✅ **More reliable** - No network issues
- ✅ **Manageable** - Can stop all simulators with one command
- ✅ **Cleaner** - Follows Elixir conventions

## Routes

The simulator **randomly** chooses one of **10 different routes** that follow **real roads** of Baton Rouge:

1. **Downtown Loop** 🏛️ - Circle through downtown via 3rd St, North Blvd, 19th St, Government St
2. **LSU Campus** 🎓 - Complete tour through campus via Highland Rd, Nicholson Dr, Stadium Dr
3. **Government Street Corridor** 🛣️ - Main east-west corridor from downtown to LSU
4. **Florida Boulevard** 🌴 - Commercial corridor in north Baton Rouge
5. **Airline Highway** ✈️ - Important north-south commercial route (US 61)
6. **I-10 to Mall** 🏢 - Interstate 10 to Mall of Louisiana
7. **Highland Road** 🌳 - Connects LSU to south Baton Rouge
8. **Perkins Road** 🛍️ - Main commercial corridor in south BR
9. **Nicholson Drive** 🏫 - Through LSU campus north to south
10. **Acadian Thruway** 🚗 - Important north-south arterial on east side

### Route Generation

Routes are generated using **OSRM (Open Source Routing Machine)**:
- **4-6 waypoints** define each route
- **OSRM returns 100-300 GPS points** following real streets
- **Automatic fallback** to simple routes if OSRM is unavailable
- **Routes last 10-20 minutes** depending on path complexity

See [ROUTES.md](ROUTES.md) for detailed information about each route.

## How to Use

### 1. From the UI (Easiest)

1. Start the server: `mix phx.server`
2. Open `http://localhost:4000`
3. Click the **"Start Vehicle"** button

Each click starts a new vehicle on a random route!

### 2. From IEx

```bash
# Terminal 1: Start server
mix phx.server

# Terminal 2: Open IEx
iex -S mix
```

#### Demo Functions

```elixir
# Standard demo (5s interval, random route)
Truckex.Simulator.Demo.run()

# Fast demo (2s interval)
Truckex.Simulator.Demo.run_fast()

# Multiple simultaneous vehicles
Truckex.Simulator.Demo.run_multiple(3)

# Subscribe to PubSub and watch events
Truckex.Simulator.Demo.subscribe_and_watch()
```

#### Direct API

```elixir
# Start a basic simulator
Truckex.start_simulator("travel-123", "truck-456", "driver-789")

# With custom interval (10 seconds)
Truckex.start_simulator(
  "travel-123",
  "truck-456",
  "driver-789",
  interval: 10_000
)

# With custom route
custom_route = [
  {30.4515, -91.1871},
  {30.4525, -91.1865},
  {30.4540, -91.1855}
]

Truckex.start_simulator(
  "travel-custom",
  "truck-999",
  "driver-alice",
  interval: 5_000,
  route: custom_route
)
```

## Monitoring

### Via Live Map

The easiest way to monitor simulators:

1. Open `http://localhost:4000`
2. Start one or more simulators
3. Watch them move on the map in real-time!

Features:
- Vehicle markers with IDs
- Colored trails showing paths
- Sidebar with vehicle stats
- Event log panel
- Click vehicles to focus/zoom

### Via Logs

The simulator generates informative console logs:

```
[info] Starting vehicle simulator:
  Travel ID: travel-BR-123
  Vehicle ID: truck-456
  Driver ID: driver-789
  Route points: 247
  Interval: 5000ms
  Estimated duration: 20m 35s

[info] [truck-456] Position 1/247: lat=30.4515, lon=-91.1871, speed=0.0 km/h
[info] [truck-456] Position 2/247: lat=30.4516, lon=-91.1869, speed=42.3 km/h
...
[info] [truck-456] Simulation completed!
  Total points: 247
  Duration: 20m 35s
```

### Via PubSub

Subscribe to real-time position updates:

```elixir
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

# You'll receive:
# {:position_update, %{
#   id: "...",
#   travel_id: "travel-123",
#   vehicle_id: "truck-456",
#   driver_id: "driver-789",
#   latitude: 30.4515,
#   longitude: -91.1871,
#   speed: 65.5,
#   timestamp: ~U[2025-01-01 12:00:00Z],
#   inserted_at: ~U[2025-01-01 12:00:00Z]
# }}
```

### Via TravelStore

Query stored positions programmatically:

```elixir
# Get all positions for a specific travel
Truckex.Delivery.TravelStore.get("travel-123")

# Get all positions from all travels
all_positions = Truckex.Delivery.TravelStore.all()

# Count total positions
length(all_positions)

# Get most recent position for a vehicle
all_positions
|> Enum.filter(&(&1.vehicle_id == "truck-456"))
|> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})
|> List.first()
```

## Complete Example

```elixir
# Terminal 1: Start Phoenix server
$ mix phx.server

# Terminal 2: Start IEx
$ iex -S mix

# Subscribe to updates
iex> Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")
:ok

# Start a simulator
iex> Truckex.Simulator.Demo.run()
{:ok, #PID<0.573.0>}

# Watch positions arrive every 5 seconds
# {:position_update, %{vehicle_id: "truck-1234", ...}}

# Check stored positions in real-time
iex> Truckex.Delivery.TravelStore.all() |> length()
5
iex> Truckex.Delivery.TravelStore.all() |> length()
12
iex> Truckex.Delivery.TravelStore.all() |> length()
23

# Open http://localhost:4000 to see the vehicle moving!
```

## Advanced Configuration

### Custom Route

Define your own GPS waypoints:

```elixir
my_route = [
  {30.4515, -91.1871},  # Start
  {30.4350, -91.1735},  # Mid-point 1
  {30.4200, -91.1600},  # Mid-point 2
  {30.4515, -91.1871}   # Back to start (loop)
]

Truckex.start_simulator(
  "travel-custom",
  "truck-999",
  "driver-custom",
  route: my_route
)
```

### Fast Simulation

For testing or demos, speed things up:

```elixir
# Update every 1 second instead of 5
Truckex.start_simulator(
  "travel-fast",
  "truck-speedy",
  "driver-fast",
  interval: 1_000
)
```

### Multiple Simulators

Simulate fleet operations:

```elixir
# Start 10 vehicles simultaneously
pids = Truckex.Simulator.Demo.run_multiple(10)

# Each will choose a random route
# Check the map at http://localhost:4000

# Stop a specific simulator
Process.exit(Enum.at(pids, 0), :normal)

# Or stop all
Enum.each(pids, &Process.exit(&1, :normal))
```

## Speed Calculation

Speed is calculated using the **Haversine formula**:

1. Calculate distance between previous and current GPS coordinates
2. Calculate time elapsed between measurements
3. Speed (km/h) = Distance (km) / Time (hours)

```elixir
# Haversine formula (simplified)
defp haversine_distance(lat1, lon1, lat2, lon2) do
  r = 6371.0  # Earth's radius in km
  # ... trigonometric calculations
  r * c
end
```

This produces realistic speeds based on actual GPS movements:
- Downtown streets: 30-50 km/h
- Main roads: 50-70 km/h
- Highways: 80-110 km/h

## Troubleshooting

### Simulator Starts But Map Doesn't Update

1. **Check if server is running**: Visit `http://localhost:4000`
2. **Check browser console**: Press F12, look for errors
3. **Enable LiveView debug**: In browser console: `liveSocket.enableDebug()`
4. **Verify PubSub**: Subscribe manually and check for events

```elixir
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")
# You should see {:position_update, ...} messages
```

### OSRM Routes Not Working

If OSRM service is unavailable, the simulator automatically falls back to simpler pre-defined routes.

Check OSRM status:
```bash
curl "http://router.project-osrm.org/route/v1/driving/-91.1871,30.4515;-91.1840,30.4540?overview=full&geometries=polyline"
```

### Clearing Stored Data and Stopping Simulators

Reset everything:

```elixir
# Via IEx - Stop all simulators
Truckex.Simulator.SimulatorRegistry.stop_all()

# Clear stored data
Truckex.Delivery.TravelStore.clear()

# Or simply click "Reset Session" button on the map UI
# (this does both: stops simulators and clears data)
```

### Simulator Crashes

Check logs for errors. Common issues:
- Invalid route coordinates
- Network issues (OSRM)
- GenStage pipeline not started

Restart the application:
```bash
mix phx.server
```

## Technical Details

### GenServer Lifecycle

```elixir
defmodule Truckex.Simulator.VehicleSimulator do
  use GenServer

  def init(opts) do
    # 1. Extract configuration
    # 2. Select or generate route
    # 3. Send first position immediately
    send(self(), :send_position)
    {:ok, state}
  end

  def handle_info(:send_position, state) do
    # 1. Get next GPS point from route
    # 2. Calculate speed (Haversine)
    # 3. Call Truckex.register_travel/2
    # 4. Schedule next position
    Process.send_after(self(), :send_position, interval)
    {:noreply, updated_state}
  end
end
```

### State Structure

```elixir
%State{
  travel_id: "travel-123",
  vehicle_id: "truck-456",
  driver_id: "driver-789",
  interval: 5_000,
  current_index: 0,
  route: [{30.45, -91.18}, ...],
  last_position: {lat, lon, timestamp},
  start_time: ~U[2025-01-01 12:00:00Z]
}
```

### Position Payload

```elixir
%{
  vehicle_id: "truck-456",
  driver_id: "driver-789",
  latitude: 30.4515,
  longitude: -91.1871,
  speed: 65.5,
  timestamp: ~U[2025-01-01 12:00:00Z]
}
```

## Managing Simulators

### Check Active Simulators

```elixir
# Count active simulators
iex> Truckex.Simulator.SimulatorRegistry.count()
5

# Get all simulator PIDs
iex> Truckex.Simulator.SimulatorRegistry.all_pids()
[#PID<0.573.0>, #PID<0.574.0>, #PID<0.575.0>, #PID<0.576.0>, #PID<0.577.0>]
```

### Stop All Simulators

```elixir
# Stop all running simulators
iex> Truckex.Simulator.SimulatorRegistry.stop_all()
5  # Returns count of stopped simulators
```

### Stop Individual Simulator

```elixir
# Get PIDs first
pids = Truckex.Simulator.SimulatorRegistry.all_pids()

# Stop a specific one
Process.exit(Enum.at(pids, 0), :shutdown)
```

## Performance Tips

1. **Limit simultaneous simulators** - 10-20 is reasonable
2. **Increase interval for many vehicles** - Use 10s instead of 5s
3. **Clear old data periodically** - Use Reset Session button
4. **Stop unused simulators** - Use `SimulatorRegistry.stop_all()`
5. **Monitor memory** - Use `:observer.start()` in IEx

## Next Steps

- See [MAP_GUIDE.md](MAP_GUIDE.md) for map interface details
- See [ROUTES.md](ROUTES.md) for route information
- Add custom routes for your region
- Integrate with real GPS devices
- Add route replay functionality

---

**Happy Simulating! 🚚💨**
