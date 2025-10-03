# 🗺️ Live Map Guide

## Overview

Truckex now has a real-time map that displays the location of all active trucks using **Leaflet.js + OpenStreetMap** - 100% free, no API keys required!

## How to Use

### 1. Start the Phoenix Server

```bash
mix phx.server
```

### 2. Access the Map

Open your browser at:

```
http://localhost:4000/map
```

### 3. Start Simulators

In another terminal, open IEx:

```bash
iex -S mix
```

And run one of the commands:

```elixir
# Standard simulator (5s interval, ~14 minutes)
Truckex.Simulator.Demo.run()

# Fast simulator (2s interval, ~6 minutes)
Truckex.Simulator.Demo.run_fast()

# Multiple vehicles
Truckex.Simulator.Demo.run_multiple(3)
```

### 4. Watch the Map

You will see:
- 🚚 **Truck markers** appearing on the map in real-time
- 🎨 **Colored trails** showing the path of each vehicle
- 📊 **Sidebar** with list of active vehicles and their statistics
- 📍 **Popups** when clicking markers with detailed information

## Features

### Interactive Map

- **Zoom and Pan**: Use mouse/touch to navigate
- **Markers**: 🚚 icon for each vehicle
- **Polylines**: Trail of the traveled path
- **Popups**: Click on marker to see details

### Vehicle Sidebar

Shows for each vehicle:
- Vehicle ID
- Driver ID
- Travel ID
- Current speed (km/h)
- Last update (timestamp)
- GPS coordinates

### Header with Statistics

- **Active Vehicles**: Number of vehicles being tracked
- **Total Events**: Total positions recorded

## Technical Architecture

### Stack

```
LiveView (Elixir)
    ↓
Phoenix PubSub
    ↓
JavaScript Hook (MapHook)
    ↓
Leaflet.js
    ↓
OpenStreetMap Tiles
```

### Data Flow

1. **Simulator** sends position via HTTP POST
2. **Controller** validates input
3. **Producer** receives event
4. **Consumer** processes and stores
5. **PubSub** broadcasts
6. **LiveView** receives update
7. **Hook** updates map via JavaScript

### Components

| Component | File | Function |
|-----------|------|----------|
| LiveView | `map_live.ex` | Manages state and PubSub |
| Template | `map_live.html.heex` | Map UI |
| Hook | `map_hook.js` | Leaflet integration |
| CSS | `app.css` | Map styles |

## Customization

### Change Initial Map Center

Edit `assets/js/map_hook.js`:

```javascript
this.map = L.map(this.el, {
  center: [30.4515, -91.1871], // Change here
  zoom: 12
});
```

### Change Trail Colors

Edit `getVehicleColor()` in `map_hook.js`:

```javascript
const colors = [
  '#3b82f6', // add or modify colors
  // ...
];
```

### Add More Information to Popup

Edit `createPopupContent()` in `map_hook.js`:

```javascript
return `
  <div class="truck-popup">
    <h3>${vehicle_id}</h3>
    <!-- Add more fields here -->
  </div>
`;
```

## Troubleshooting

### Map Doesn't Load

1. Check if you have internet (to download OpenStreetMap tiles)
2. Open browser console (F12) and check for errors
3. Confirm Leaflet was loaded: `window.L` should exist

### Markers Don't Appear

1. Check if the simulator is running
2. In the browser console, type: `liveSocket.enableDebug()`
3. See if `update-position` events are arriving

### Slow Performance

1. Reduce the number of simultaneous simulators
2. Clear old positions: `Truckex.Delivery.TravelStore.clear()`
3. Increase simulator interval: `interval: 10_000`

## Next Steps

### Suggested Features

- [ ] Filter by specific vehicle
- [ ] Marker clustering when there are many vehicles
- [ ] Traffic density heatmap
- [ ] Replay of previous routes
- [ ] Export route to GPX/KML
- [ ] Alerts for route deviations
- [ ] Dark mode for the map

### Technical Improvements

- [ ] Tile cache for offline use
- [ ] Polyline compression (Douglas-Peucker algorithm)
- [ ] Debounce very frequent updates
- [ ] E2E tests with Wallaby
- [ ] Metrics with Telemetry

## Resources

- [Leaflet Documentation](https://leafletjs.com/reference.html)
- [OpenStreetMap](https://www.openstreetmap.org/)
- [Phoenix LiveView Hooks](https://hexdocs.pm/phoenix_live_view/js-interop.html#client-hooks)

---

**Tip**: For a complete experience, open the map on one screen and IEx on another. You'll see positions updating in real-time! 🚀
