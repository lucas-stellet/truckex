# Vehicle Simulator

The vehicle simulator allows you to test the real-time tracking system without needing actual data.

## How It Works

The `VehicleSimulator` is a GenServer that:
- Simulates a truck traveling through Baton Rouge, Louisiana
- Sends GPS positions every 5 seconds (configurable)
- Approximate duration: 14 minutes
- Automatically calculates speed between points using Haversine formula
- Sends data via HTTP POST to `/travel/events/:travel_id`

## Routes

The simulator **randomly** chooses one of **10 different routes** that follow **real roads** of Baton Rouge:

1. **Downtown Loop** - Circle through downtown following 3rd St, North Blvd, 19th St, Government St
2. **LSU Campus** - Complete tour through campus via Highland Rd, Nicholson Dr, Stadium Dr, Dalrymple Dr
3. **Government Street Corridor** - From downtown to LSU area via Government St
4. **Florida Boulevard** - East-west corridor in north Baton Rouge
5. **Airline Highway** - Important north-south commercial corridor
6. **I-10 to Mall** - Interstate 10 to Mall of Louisiana
7. **Highland Road** - Connects LSU to south Baton Rouge
8. **Perkins Road** - Main commercial corridor
9. **Nicholson Drive** - Through LSU campus
10. **Acadian Thruway** - Important north-south corridor

Each route has **150-180 interpolated points** following the roads, lasting **12-15 minutes** with 5-second intervals.

## How to Use

### 1. Start the Server

```bash
mix phx.server
```

### 2. In Another Terminal, Start IEx

```bash
iex -S mix
```

### 3. Use the Demo Functions

```elixir
# Standard demo (5s between positions, ~14 minutes, 173 points)
Truckex.Simulator.Demo.run()

# Fast demo (2s between positions, ~6 minutes)
Truckex.Simulator.Demo.run_fast()

# Multiple simultaneous vehicles
Truckex.Simulator.Demo.run_multiple(3)

# Subscribe to PubSub and see real-time updates
Truckex.Simulator.Demo.subscribe_and_watch()
```

### 4. Or Use Directly

```elixir
# Start a custom simulator
Truckex.start_simulator("travel-123", "truck-456", "driver-789")

# With custom interval (10 seconds)
Truckex.start_simulator("travel-123", "truck-456", "driver-789", interval: 10_000)
```

## Monitoring

### Via Logs

The simulator generates informative logs:

```
[truck-456] Position 5/20: lat=30.412, lon=-91.178, speed=65.3 km/h
```

### Via PubSub

Subscribe to the `truck_positions` topic:

```elixir
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

# Now you will receive messages:
# {:position_update, event}
```

### Via TravelStore

Query stored positions:

```elixir
# All positions of a trip
Truckex.Delivery.TravelStore.get("travel-123")

# All positions of all trips
Truckex.Delivery.TravelStore.all()
```

## Complete Example

```elixir
# Terminal 1: Start server
$ mix phx.server

# Terminal 2: IEx
$ iex -S mix

# In IEx:
iex> Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")
:ok

iex> Truckex.Simulator.Demo.run()
# Now you'll see positions being sent every 5 seconds
# The complete journey will take ~14 minutes

# As positions arrive, you'll receive:
# {:position_update, %{id: "...", travel_id: "...", latitude: ..., ...}}

# Query stored positions in real-time
iex> Truckex.Delivery.TravelStore.all() |> length()
# You'll see the number growing: 1, 2, 3, ..., up to 173

iex> Truckex.Delivery.TravelStore.get("travel-BR-123")
[%{id: "...", travel_id: "travel-BR-123", latitude: 30.4515, ...}, ...]
```

## Advanced Configuration

### Custom Route

```elixir
custom_route = [
  {30.4515, -91.1871},
  {30.4525, -91.1865},
  {30.4540, -91.1855}
]

Truckex.start_simulator(
  "travel-custom",
  "truck-999",
  "driver-custom",
  interval: 5_000,
  route: custom_route
)
```

### Multiple Simulators

```elixir
# Start 5 vehicles simultaneously
pids = Truckex.Simulator.Demo.run_multiple(5)

# Stop a specific simulator
Process.exit(Enum.at(pids, 0), :normal)
```

## Troubleshooting

### Simulator Doesn't Send Positions

Check if the Phoenix server is running at `http://localhost:4000`

### Changing the Base URL

Edit `lib/truckex/simulator/vehicle_simulator.ex`:

```elixir
@base_url "http://localhost:4000"  # Change here
```

### Clearing Stored Data

```elixir
Truckex.Delivery.TravelStore.clear()
```
