# 🗺️ Live Map Guide

## Overview

Truckex features a **real-time interactive map** that displays the location of all active trucks using **Leaflet.js + OpenStreetMap** - 100% free, no API keys required!

The map provides a complete fleet management interface with vehicle tracking, event logging, and interactive controls.

## Quick Start

### 1. Start the Phoenix Server

```bash
mix phx.server
```

### 2. Access the Map

Open your browser at:

```
http://localhost:4000
```

### 3. Start Vehicles

**Option A: Use the UI (Easiest)**
- Click the **"Start Vehicle"** button (bottom-left)
- Each click starts a new vehicle on a random route
- Watch it appear on the map instantly!

**Option B: Use IEx**

```bash
iex -S mix
iex> Truckex.Simulator.Demo.run()
iex> Truckex.Simulator.Demo.run_multiple(3)  # Multiple vehicles
```

### 4. Watch in Real-Time

You'll see:
- 🚚 **Vehicle markers** appearing and moving
- 🎨 **Colored trails** showing traveled paths
- 📊 **Sidebar** with vehicle statistics updating live
- 📋 **Event log** (click "Event Log" button) showing all updates

## User Interface

### Header Bar

Located at the top with gradient blue background:

**Left Side:**
- 🚚 **App Title**: "Truckex Live Tracking"
- 📍 **Subtitle**: "Real-time truck positions in Baton Rouge, LA"

**Right Side Statistics:**
- **Active Vehicles**: Count of vehicles currently tracked
- **Total Events**: Total position updates received
- **Loading State**: Shows ⏳ while initial data loads

### Interactive Map

**Features:**
- **Zoom**: Use mouse wheel or +/- buttons
- **Pan**: Click and drag to move around
- **Markers**: 🚚 icon for each vehicle
- **Polylines**: Colored trails showing vehicle paths
- **Popups**: Click markers to see vehicle details

**Map Controls:**
- Zoom in/out buttons (top-left)
- Attribution (bottom-right)
- Default view: Baton Rouge, LA centered at zoom level 12

### Vehicles Sidebar

**Location**: Top-right corner

**Shows for each vehicle:**
- 🚚 **Vehicle ID**: Unique identifier
- 👤 **Driver ID**: Assigned driver
- 🎫 **Travel ID**: Journey identifier
- 🏃 **Speed**: Current speed in km/h (highlighted in blue)
- ⏰ **Last Update**: Time of last position (HH:MM:SS format)
- 📍 **GPS Coordinates**: Latitude, Longitude (4 decimal places)

**Interactions:**
- **Click any vehicle** to center map on it with zoom
- **Hover** for subtle highlight effect
- **Empty state** shows friendly message when no vehicles active

### Event Log Panel

**Location**: Bottom-left, above action buttons

**Toggle States:**

**Closed** (default):
- Compact button showing 📊 "Event Log"
- Click to expand

**Open**:
- Full panel with purple gradient header
- Real-time event stream (up to 50 most recent)
- Scrollable content area
- Click ✕ to close

**Event Descriptions:**

🆕 **New Vehicle**:
```
🆕 New vehicle truck-1234 started journey on travel-5678 (Driver: driver-abc) at 30.4515, -91.1871
```

📍 **Position Update**:
```
📍 truck-1234 updated position: 30.4520, -91.1865 traveling at 45.3 km/h
```

Each event shows:
- Descriptive message in English
- Timestamp (HH:MM:SS)
- Color-coded hover effect

### Action Buttons

#### Start Vehicle Button

**Location**: Bottom-left
**Color**: Green
**Icon**: 🚚

**Function**:
- Starts a new vehicle simulator
- Generates unique IDs automatically
- Selects random route from 10 available routes
- Shows success/error flash message

**Click to:**
- Launch vehicle immediately
- See it appear on map in ~1 second
- Track it in the vehicles sidebar

#### Reset Session Button

**Location**: Bottom-right
**Color**: Red
**Icon**: 🔄

**Function**:
- **Stops all running simulators** (terminates processes)
- Clears all stored events
- Removes all vehicles from map
- Resets counters to zero
- Clears event log

**Use when:**
- Testing/demoing repeatedly
- Map gets too crowded
- Want to start fresh
- Need to stop all active vehicles

**Note**: This completely resets the session and stops all vehicle processes

#### Event Log Button

**Location**: Bottom-left (when collapsed)
**Color**: Purple
**Icon**: 📊

**Function**:
- Toggles event log panel open/closed
- Preserves event history when closed
- Auto-scrolls to show newest events

## Features in Detail

### Vehicle Focus

**How it Works:**

1. Click any vehicle in the sidebar
2. Map smoothly animates to center on that vehicle
3. Zooms to level 16 for detailed view
4. Accounts for sidebar width (offsets 160px to the left)

**Perfect for:**
- Inspecting specific vehicle location
- Following a vehicle's journey
- Comparing vehicle positions

**Technical Details:**
- Uses Leaflet's `setView()` with animation
- Offset calculation ensures vehicle is visually centered
- Zoom level 16 provides street-level detail

### Real-Time Updates

**Update Flow:**

```
Vehicle Simulator
    ↓
Truckex.register_travel/2
    ↓
GenStage Pipeline
    ↓
Phoenix.PubSub broadcast
    ↓
LiveView receives {:position_update, event}
    ↓
JavaScript Hook updates map
    ↓
Map markers & trails update
```

**Performance:**
- Uses LiveView Streams for efficient DOM updates
- Only sends position deltas to client
- Polylines update incrementally
- No full page reloads

### Vehicle Trails

Each vehicle gets a **unique color** for its trail:

**Colors** (in order):
1. 🔵 Blue (`#3b82f6`)
2. 🟢 Green (`#10b981`)
3. 🔴 Red (`#ef4444`)
4. 🟡 Yellow (`#f59e0b`)
5. 🟣 Purple (`#a855f7`)
6. 🟠 Pink (`#ec4899`)
7. 🔵 Indigo (`#6366f1`)
8. 🟢 Teal (`#14b8a6`)
9. 🟠 Orange (`#f97316`)
10. 🟣 Violet (`#8b5cf6`)

Colors cycle if more than 10 vehicles.

**Trail Properties:**
- Width: 3px
- Opacity: 70%
- Smooth curves following GPS points

### Loading States

**Initial Load:**
- Header shows ⏳ emoji
- "Active Vehicles" displays loading indicator
- Uses `AsyncResult` pattern

**After Load:**
- Shows actual vehicle count
- Historical positions rendered on map
- Event log populated if opened

### Empty States

**No Vehicles:**
```
🚛
No vehicles currently tracking
Start a simulator to see vehicles on the map
```

**No Events:**
```
📋
No events yet
Events will appear here in real-time
```

## Technical Architecture

### Stack

| Layer | Technology |
|-------|-----------|
| UI | Phoenix LiveView, HEEx templates |
| Styling | TailwindCSS |
| Map | Leaflet.js |
| Tiles | OpenStreetMap |
| Real-time | Phoenix PubSub |
| State | LiveView Streams, Assigns |
| Client-side | JavaScript Hooks |

### Data Flow

**Initial Load:**

1. Client connects to LiveView
2. LiveView loads recent positions asynchronously
3. Positions sent to client via `push_event("load-positions")`
4. MapHook renders all positions on map

**Real-time Updates:**

1. Simulator sends position
2. TravelConsumer broadcasts via PubSub
3. LiveView receives in `handle_info/2`
4. Updates streams and assigns
5. Pushes event to client
6. MapHook updates map incrementally

### Components

| Component | File | Responsibility |
|-----------|------|---------------|
| LiveView | `map_live.ex` | State management, PubSub subscription |
| Template | `map_live.html.heex` | UI structure and layout |
| MapHook | `map_hook.js` | Leaflet integration, map updates |
| Styles | `app.css` | Custom styling, map container |

### LiveView Events

**Client → Server:**

- `start_simulator` - Starts new vehicle
- `reset_session` - Clears all data
- `toggle_event_log` - Opens/closes event panel
- `focus_vehicle` - Centers map on vehicle

**Server → Client:**

- `load-positions` - Initial positions on load
- `update-position` - Real-time position update
- `focus-vehicle` - Center/zoom on vehicle
- `clear-map` - Remove all markers and trails

### JavaScript Hook

**Initialization:**

```javascript
mounted() {
  this.map = L.map(this.el, {
    center: [30.4515, -91.1871],  // Baton Rouge
    zoom: 12
  });

  // Add OpenStreetMap tiles
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png').addTo(this.map);
}
```

**Event Handlers:**

- `load-positions` - Renders initial vehicles
- `update-position` - Updates vehicle marker & trail
- `focus-vehicle` - Animates to vehicle with offset
- `clear-map` - Removes all layers

**State:**

- `vehicleMarkers` - Map of vehicle_id → marker
- `vehicleTrails` - Map of vehicle_id → polyline
- `vehiclePositions` - Map of vehicle_id → [positions]
- `colorMap` - Map of vehicle_id → color

## Customization

### Change Map Center

Edit `assets/js/map_hook.js`:

```javascript
this.map = L.map(this.el, {
  center: [YOUR_LAT, YOUR_LON],
  zoom: 12
});
```

### Change Initial Zoom

```javascript
this.map = L.map(this.el, {
  center: [30.4515, -91.1871],
  zoom: 14  // Closer zoom
});
```

### Add More Trail Colors

Edit `getVehicleColor()` in `map_hook.js`:

```javascript
const colors = [
  '#3b82f6',  // Blue
  '#10b981',  // Green
  '#your-color-here',  // Your color
  // ...
];
```

### Customize Vehicle Icon

Edit `createVehicleMarker()` in `map_hook.js`:

```javascript
const icon = L.divIcon({
  html: '🚛',  // Change emoji
  className: 'vehicle-marker',
  iconSize: [32, 32]  // Change size
});
```

### Adjust Focus Offset

Edit `focus_vehicle` handler in `map_live.ex`:

```elixir
sidebar_width_px = 320  # Adjust this
offset_x = div(sidebar_width_px, 2)
```

### Change Event Log Limit

Edit `handle_info` in `map_live.ex`:

```elixir
|> stream_insert(:event_log, log_entry, at: 0, limit: 100)  # More events
```

## Troubleshooting

### Map Doesn't Load

**Check:**
1. Internet connection (needed for OpenStreetMap tiles)
2. Browser console (F12) for JavaScript errors
3. Verify Leaflet loaded: Run `window.L` in console

**Solution:**
- Refresh page
- Clear browser cache
- Check if port 4000 is accessible

### Markers Don't Appear

**Debug Steps:**

1. Enable LiveView debug:
   ```javascript
   liveSocket.enableDebug()
   ```

2. Check if events arrive:
   ```elixir
   Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")
   ```

3. Verify simulator is running:
   ```elixir
   Truckex.Delivery.TravelStore.all() |> length()
   ```

### Trails Don't Show

**Possible causes:**
- Vehicle only sent 1 position (need 2+ for trail)
- Trail color same as background
- Zoom level too far out

**Solution:**
- Wait for 2-3 position updates
- Try different zoom level
- Check vehicle has multiple positions in TravelStore

### Slow Performance

**Symptoms:**
- Laggy map movements
- Delayed position updates
- Browser feels slow

**Solutions:**

1. **Reduce vehicles**: Limit to 10-15 simultaneous
2. **Clear old data**: Click "Reset Session"
3. **Increase interval**:
   ```elixir
   Truckex.start_simulator(..., interval: 10_000)  # 10s instead of 5s
   ```
4. **Monitor memory**: Use `:observer.start()` in IEx

### Focus Doesn't Center Properly

**Cause**: Sidebar width changed in CSS

**Solution**: Update offset in `map_live.ex`:

```elixir
# Match your sidebar width
sidebar_width_px = YOUR_SIDEBAR_WIDTH
offset_x = div(sidebar_width_px, 2)
```

### Event Log Doesn't Update

**Check:**
- Panel is open (click "Event Log" button)
- Events are being received (check TotalEvents counter)
- Browser console for errors

**Solution:**
- Toggle panel closed and open again
- Refresh page
- Check PubSub subscription in LiveView

## Advanced Usage

### Monitor Multiple Maps

Open multiple browser tabs to `http://localhost:4000`:
- All tabs receive same updates via PubSub
- Each maintains independent map state
- Perfect for multi-monitor setups

### Integration with IEx

```elixir
# Start Phoenix
iex -S mix phx.server

# Subscribe to see all events
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

# Start vehicles from IEx
Truckex.Simulator.Demo.run_multiple(5)

# Watch map update in browser
# See events in IEx simultaneously
```

### Performance Monitoring

```elixir
# Start Erlang Observer
:observer.start()

# Navigate to Applications tab
# Watch Truckex.Delivery.TravelStore memory usage

# Monitor message queue lengths
# Check LiveView processes
```

### Custom Event Handlers

Add your own events in `map_hook.js`:

```javascript
this.handleEvent("my-custom-event", (data) => {
  // Your custom map logic
  console.log("Custom event:", data);
});
```

Trigger from LiveView:

```elixir
socket
|> push_event("my-custom-event", %{custom: "data"})
```

## Best Practices

1. **Start with few vehicles** (2-3) to understand behavior
2. **Use Event Log** to debug position updates
3. **Reset Session** regularly during testing
4. **Monitor Total Events** counter to gauge system load
5. **Check browser console** for JavaScript errors
6. **Use vehicle focus** to inspect specific vehicles
7. **Limit simultaneous vehicles** to 10-20 for best performance

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `+` / `-` | Zoom in/out |
| Arrow keys | Pan map (if map focused) |
| `F12` | Open developer console |
| `Ctrl+R` | Refresh page |
| `Ctrl+Shift+R` | Hard refresh (clear cache) |

## Mobile Support

The map is responsive and works on mobile devices:

- Touch to pan
- Pinch to zoom
- Tap markers for popups
- Tap vehicles in sidebar to focus
- Collapsible panels adapt to screen size

**Note**: Performance may vary on older mobile devices with many vehicles.

## Resources

- [Leaflet Documentation](https://leafletjs.com/reference.html)
- [OpenStreetMap](https://www.openstreetmap.org/)
- [Phoenix LiveView Hooks](https://hexdocs.pm/phoenix_live_view/js-interop.html#client-hooks)
- [TailwindCSS](https://tailwindcss.com/)

## Next Steps

### Suggested Features to Implement

- [ ] **Vehicle filtering** - Show/hide specific vehicles
- [ ] **Time-based replay** - Replay historical routes
- [ ] **Heatmap layer** - Show traffic density
- [ ] **Route prediction** - Show expected path
- [ ] **Geofencing** - Alerts when vehicles enter/exit zones
- [ ] **Dark mode** - Toggle dark map tiles
- [ ] **Export data** - Download routes as GPX/KML
- [ ] **Search** - Find vehicles by ID
- [ ] **Clustering** - Group markers when zoomed out
- [ ] **Notifications** - Browser notifications for events

### Technical Improvements

- [ ] Persist positions to database for replay
- [ ] Add E2E tests with Wallaby
- [ ] Implement tile caching for offline use
- [ ] Add Telemetry metrics and dashboards
- [ ] Polyline compression (Douglas-Peucker)
- [ ] WebSocket fallback for better compatibility
- [ ] SSE support for event streaming

---

**Enjoy tracking your fleet in real-time! 🚚📍**
