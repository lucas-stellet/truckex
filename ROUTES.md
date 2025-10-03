# 🗺️ Available Routes

The system has 10 different routes through Baton Rouge, Louisiana, that follow real streets and highways. Each simulator randomly selects one route when starting.

## Routes Overview

### 1. Downtown Loop 🏛️
**Description**: Complete circle through downtown Baton Rouge
**Streets**: 3rd Street → North Boulevard → 19th Street → Government Street → Riverside
**Points of Interest**:
- State Capitol
- Downtown Business District
- Old State Capitol
- Mississippi Riverfront

**Characteristics**:
- Dense urban traffic
- Moderate speeds (30-50 km/h)
- Many intersections

---

### 2. LSU Campus 🎓
**Description**: Complete tour through Louisiana State University campus
**Streets**: Highland Road → Nicholson Drive → Stadium Drive → Dalrymple Drive
**Points of Interest**:
- LSU Tiger Stadium
- Main campus buildings
- Nicholson Gateway
- Highland Road entrance

**Characteristics**:
- University area
- Reduced speeds (20-40 km/h)
- Heavy traffic during class hours

---

### 3. Government Street Corridor 🛣️
**Description**: Important east-west corridor connecting downtown to LSU
**Streets**: Government Street (complete)
**Points of Interest**:
- State Capitol
- Mid-City District
- Highland Road intersection
- LSU North Gates

**Characteristics**:
- Main commercial avenue
- Medium speeds (40-60 km/h)
- Constant traffic

---

### 4. Florida Boulevard 🌴
**Description**: Main commercial corridor in north Baton Rouge
**Streets**: Florida Boulevard (east-west)
**Points of Interest**:
- North Baton Rouge Shopping
- Multiple shopping centers
- Residential areas

**Characteristics**:
- High commercial density
- Variable speeds (30-60 km/h)
- Many traffic lights

---

### 5. Airline Highway ✈️
**Description**: North-south corridor, important commercial route
**Streets**: Airline Highway (US 61)
**Points of Interest**:
- Baton Rouge Metropolitan Airport
- Commercial strip
- Hotels and restaurants

**Characteristics**:
- Fast route
- High speeds (50-80 km/h)
- Fewer intersections

---

### 6. I-10 to Mall 🏢
**Description**: Interstate 10 to Mall of Louisiana
**Streets**: I-10 East/West
**Points of Interest**:
- Interstate 10
- Mall of Louisiana
- Siegen Lane exit
- Bluebonnet area

**Characteristics**:
- Interstate highway
- Maximum speeds (80-110 km/h)
- Continuous flow

---

### 7. Highland Road 🌳
**Description**: Connects LSU to south Baton Rouge
**Streets**: Highland Road
**Points of Interest**:
- LSU South Campus
- Perkins Road intersection
- Residential neighborhoods
- Bluebonnet area

**Characteristics**:
- Tree-lined avenue
- Medium speeds (40-60 km/h)
- Premium residential zone

---

### 8. Perkins Road 🛍️
**Description**: Main commercial corridor in south Baton Rouge
**Streets**: Perkins Road
**Points of Interest**:
- Perkins Rowe shopping center
- Multiple retail strips
- Restaurants
- Office buildings

**Characteristics**:
- Very high commercial density
- Low-medium speeds (30-50 km/h)
- Heavy traffic

---

### 9. Nicholson Drive 🏫
**Description**: Crosses LSU campus from north to south
**Streets**: Nicholson Drive
**Points of Interest**:
- LSU Campus (complete)
- Athletic facilities
- Academic buildings
- Student unions

**Characteristics**:
- University campus
- Very low speeds (20-35 km/h)
- Pedestrians and cyclists

---

### 10. Acadian Thruway 🚗
**Description**: Important north-south artery on the east side
**Streets**: Acadian Thruway
**Points of Interest**:
- East Baton Rouge
- Medical district
- Commercial areas
- Residential zones

**Characteristics**:
- Medium-sized route
- Medium speeds (45-65 km/h)
- Consistent traffic

---

## Technical Features

### Route Generation with OSRM

Routes are dynamically generated using **OSRM (Open Source Routing Machine)**, which ensures:
- ✅ **Real routes** following actual streets and highways
- ✅ **Respects traffic rules** (one-way streets, restrictions, etc.)
- ✅ **Smooth and realistic curves**
- ✅ **100% free and open-source** (no API keys required)

Each route is defined by **waypoints** (passage points) and OSRM calculates the best path between them:
- **4-6 waypoints** per route define the trajectory
- **OSRM returns 100-300 detailed GPS points**
- **Fallback routes** (simple) if OSRM is unavailable

### Speed Calculation

Speed is calculated using the **Haversine formula** which considers:
- Real distance between two GPS points
- Time elapsed between measurements
- Results in realistic speeds for each type of road

```elixir
# Haversine distance calculation (simplified)
defp haversine_distance(lat1, lon1, lat2, lon2) do
  r = 6371.0  # Earth's radius in kilometers

  dlat = degrees_to_radians(lat2 - lat1)
  dlon = degrees_to_radians(lon2 - lon1)

  a =
    :math.sin(dlat / 2) * :math.sin(dlat / 2) +
      :math.cos(degrees_to_radians(lat1)) * :math.cos(degrees_to_radians(lat2)) *
        :math.sin(dlon / 2) * :math.sin(dlon / 2)

  c = 2 * :math.atan2(:math.sqrt(a), :math.sqrt(1 - a))

  r * c  # Distance in km
end
```

**Speed formula:**
```
Speed (km/h) = Distance (km) / Time (hours)
```

This produces realistic speeds:
- Downtown streets: 30-50 km/h
- Main roads: 50-70 km/h
- Highways: 80-110 km/h

### Duration

With default 5-second interval:
- **OSRM-generated routes**: Variable (10-20 minutes depending on path)
- **Fallback routes**: ~5-8 minutes
- **Duration determined** by the number of points returned by OSRM

Route duration estimate shown at simulator startup:
```
[info] Starting vehicle simulator:
  Travel ID: travel-BR-123
  Vehicle ID: truck-456
  Driver ID: driver-789
  Route points: 247
  Interval: 5000ms
  Estimated duration: 20m 35s
```

## How Routes Are Chosen

### Automatic Selection

When starting a simulator without specifying a route, one is randomly chosen:

```elixir
# Automatically chooses a random route
Truckex.start_simulator("travel-123", "truck-456", "driver-789")
```

### Custom Route

You can specify your own GPS coordinates:

```elixir
# Define custom route
custom_route = [
  {30.4515, -91.1871},  # Start point
  {30.4520, -91.1870},  # Mid-point
  {30.4525, -91.1865}   # End point
]

# Use custom route
Truckex.start_simulator(
  "travel-123",
  "truck-456",
  "driver-789",
  route: custom_route
)
```

### Get Specific Route

Access routes directly via the Routes module:

```elixir
# Get a specific route (1-10)
route = Truckex.Simulator.Routes.get_route(1)

# Get random route
route = Truckex.Simulator.Routes.random_route()

# View waypoints for a route
waypoints = Truckex.Simulator.Routes.get_waypoints(1)
```

## Map Visualization

On the real-time map (`http://localhost:4000/map`), you'll see:
- **Markers** at current vehicle position
- **Colored polylines** showing the traveled path
- **Popups** with information when clicking markers
- **Sidebar** with vehicle list and speeds
- **Event log** showing position updates

### Features:
- Each vehicle gets a unique trail color
- Click vehicle in sidebar to focus on it
- Watch vehicles move in real-time
- Multiple vehicles can run simultaneously

## Adding New Routes

To add a new route, edit `lib/truckex/simulator/routes.ex`:

### 1. Define the Waypoints (Passage Points)

```elixir
defp get_waypoints(11), do: [
  # Initial waypoint
  {30.4515, -91.1871}, # Downtown
  # Intermediate points (optional)
  {30.4200, -91.1600}, # Mid-point
  # Final waypoint (can be same as initial for loops)
  {30.4515, -91.1871}  # Back to start
]
```

**Tips for choosing waypoints:**
- Use 4-6 points for best results
- Select points on major streets/intersections
- Ensure points are accessible by road
- First and last point can be the same for circular routes

### 2. Add Fallback Route (If OSRM Fails)

```elixir
defp fallback_route(11) do
  [
    {30.4515, -91.1871},
    {30.4350, -91.1735},
    {30.4200, -91.1600},
    {30.4515, -91.1871}
  ]
end
```

**Fallback route guidelines:**
- Should follow roughly the same path as waypoints
- Can be simpler (fewer points)
- Used when OSRM service is unavailable
- Ensures simulator always works

### 3. Update the Guard Clause in `get_route/1`

```elixir
def get_route(index) when index in 1..11 do  # Was 1..10
  # ...
end
```

### 4. Update `random_route/0` if Needed

The random route function automatically uses the range:

```elixir
def random_route do
  index = :rand.uniform(11)  # Update maximum
  get_route(index)
end
```

Done! OSRM will automatically generate the complete route following real streets.

## Route Structure

### Waypoints
**Purpose**: Define the general path
**Count**: 4-6 per route
**Format**: `{latitude, longitude}`

Example:
```elixir
[
  {30.4515, -91.1871},  # Point A
  {30.4540, -91.1840},  # Point B
  {30.4510, -91.1834},  # Point C
  {30.4515, -91.1871}   # Back to A
]
```

### OSRM-Generated Route
**Purpose**: Detailed GPS points following real streets
**Count**: 100-300 points
**Format**: `[{lat, lon}, {lat, lon}, ...]`

**Process:**
1. Takes waypoints as input
2. Calls OSRM API
3. Decodes polyline response
4. Returns detailed GPS coordinates

### Fallback Route
**Purpose**: Backup if OSRM unavailable
**Count**: 30-50 points (simpler)
**Format**: `[{lat, lon}, {lat, lon}, ...]`

## Debugging Routes

### View Route in IEx

```elixir
# Get random route (uses OSRM)
iex> route = Truckex.Simulator.Routes.random_route()
iex> length(route)
247  # Number varies - generated by OSRM

iex> route |> Enum.take(5)
[{30.4515, -91.1871}, {30.4516, -91.1869}, ...]

# Get specific route
iex> route = Truckex.Simulator.Routes.get_route(1)
[info] Route 1 loaded from OSRM with 247 points
[{30.4515, -91.1871}, ...]

# Test only fallback (without OSRM)
iex> Truckex.Simulator.Routes.fallback_route(1)
[{30.4515, -91.1871}, {30.4530, -91.1871}, ...]
```

### View Waypoints

```elixir
# See waypoints for a route
iex> waypoints = Truckex.Simulator.Routes.get_waypoints(1)
[{30.4515, -91.1871}, {30.4540, -91.1840}, {30.4510, -91.1834}, {30.4515, -91.1871}]
```

### Test OSRM Directly

Test if OSRM service is working:

```bash
# Test OSRM API
curl "http://router.project-osrm.org/route/v1/driving/-91.1871,30.4515;-91.1840,30.4540?overview=full&geometries=polyline"
```

Should return JSON with route information.

### Visualize Route

1. Start a simulator with a specific route
2. Open `http://localhost:4000/map`
3. Watch the vehicle follow the route
4. Check if it follows real streets

```elixir
# Start simulator with route 1
route = Truckex.Simulator.Routes.get_route(1)
Truckex.start_simulator("travel-test", "truck-test", "driver-test", route: route)
```

## Route Quality

### OSRM Routes (Preferred)
✅ Follow real streets
✅ Respect traffic rules
✅ Smooth curves
✅ Realistic paths
✅ Variable point density

### Fallback Routes
⚠️ Simplified paths
⚠️ Straight lines between points
⚠️ May cut through buildings
✅ Always available
✅ Good for testing

## Performance Considerations

### Route Length Impact

**Short routes** (100-150 points):
- Duration: 8-12 minutes
- Memory: Low
- Good for: Testing, demos

**Medium routes** (150-250 points):
- Duration: 12-20 minutes
- Memory: Medium
- Good for: Realistic simulation

**Long routes** (250+ points):
- Duration: 20+ minutes
- Memory: Higher
- Good for: Long-haul simulation

### Multiple Vehicles

When running many vehicles:
- Each vehicle has its own route in memory
- 10 vehicles = ~2000 GPS points in memory
- Consider using longer intervals (10s instead of 5s)
- Reset session periodically to clear old data

## Common Issues

### OSRM Not Working

**Symptoms:**
- Routes are very simple (few points)
- Routes are straight lines
- Log shows "Using fallback route"

**Causes:**
- No internet connection
- OSRM service down
- Firewall blocking requests

**Solutions:**
- Check internet connection
- Test OSRM API directly (curl command above)
- Use fallback routes (automatic)

### Route Seems Wrong

**Check:**
1. Waypoints are in correct order
2. Waypoints are on roads (not in water/buildings)
3. OSRM successfully generated route (check logs)
4. View on map to visually verify

### Vehicle Stops Midway

**Possible causes:**
- Simulator process crashed
- All route points completed
- Error in route coordinates

**Debug:**
```elixir
# Check if simulator is still running
Process.alive?(pid)

# Check route length
length(route)

# Monitor logs for errors
```

## Best Practices

1. **Use 4-6 waypoints** for optimal OSRM results
2. **Choose waypoints on major streets** for better routing
3. **Test routes visually** on the map before using in production
4. **Provide fallback routes** for offline operation
5. **Name routes descriptively** in comments
6. **Document points of interest** for each route
7. **Keep routes realistic** (follow actual traffic patterns)

## Examples

### Circular Route (Loop)

```elixir
# Downtown loop - starts and ends at same point
waypoints = [
  {30.4515, -91.1871},  # State Capitol
  {30.4540, -91.1840},  # North Blvd
  {30.4510, -91.1834},  # Government St
  {30.4515, -91.1871}   # Back to Capitol
]
```

### Point-to-Point Route

```elixir
# LSU to Mall of Louisiana
waypoints = [
  {30.4133, -91.1800},  # LSU Campus
  {30.3850, -91.1450},  # I-10 East
  {30.4050, -91.0900}   # Mall of Louisiana
]
```

### Highway Route

```elixir
# I-10 corridor
waypoints = [
  {30.4200, -91.1500},  # Dalrymple Dr
  {30.3950, -91.1000},  # I-10 East
  {30.3850, -91.0500}   # Siegen Lane
]
```

---

**Tip**: Start multiple simulators to see different routes simultaneously on the map! 🚚📍

**Note about OSRM**: If offline or if the OSRM service is unavailable, the system automatically uses fallback routes (simpler, but functional).
