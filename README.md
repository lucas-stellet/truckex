# 🚚 Truckex - Real-Time Vehicle Tracking System

A real-time vehicle tracking system built with Phoenix LiveView, featuring live map visualization, vehicle simulation, and event streaming. Track multiple vehicles simultaneously as they navigate through Baton Rouge, Louisiana.

![Phoenix](https://img.shields.io/badge/phoenix-1.7+-orange.svg)
![Elixir](https://img.shields.io/badge/elixir-1.15+-purple.svg)
![LiveView](https://img.shields.io/badge/liveview-0.20+-blue.svg)

## ✨ Features

### 🗺️ Live Map Visualization
- **Real-time tracking** of multiple vehicles on an interactive map
- **Leaflet.js + OpenStreetMap** integration (100% free, no API keys)
- **Colored trails** showing vehicle paths
- **Vehicle focus** - Click on any vehicle to center and zoom the map
- **Responsive sidebar** displaying active vehicles with stats

### 📊 Event Streaming
- **Real-time event log** showing all position updates
- **Collapsible panel** with descriptive messages
- **Stream-based updates** for optimal performance
- **Event history** with timestamps

### 🚗 Vehicle Simulator
- **10 realistic routes** through Baton Rouge following real streets
- **OSRM-powered routing** with automatic fallback routes
- **Haversine-based speed calculation** for realistic velocities
- **Configurable intervals** and custom routes
- **Start vehicles directly from the UI** with one click

### 🏗️ Architecture
- **GenStage Producer/Consumer** for event processing
- **Phoenix PubSub** for real-time broadcasting
- **In-memory storage** with Agent (TravelStore)
- **LiveView Streams** for efficient DOM updates
- **AsyncResult** for loading states

## 🚀 Quick Start

### Prerequisites

- Elixir 1.15+
- Phoenix 1.7+
- PostgreSQL (for development)

### Installation

1. **Clone and setup:**
   ```bash
   git clone <repo-url>
   cd truckex
   mix setup
   ```

2. **Start the server:**
   ```bash
   mix phx.server
   ```

3. **Open the live map:**
   ```
   http://localhost:4000/map
   ```

4. **Start a vehicle simulator** (click "Start Vehicle" button on the map, or use IEx):
   ```elixir
   iex -S mix
   iex> Truckex.Simulator.Demo.run()
   ```

That's it! You'll see vehicles moving on the map in real-time. 🎉

## 📖 Documentation

- **[MAP_GUIDE.md](MAP_GUIDE.md)** - Complete guide to the live map interface
- **[SIMULATOR.md](SIMULATOR.md)** - Vehicle simulator documentation
- **[ROUTES.md](ROUTES.md)** - Available routes and how to add new ones
- **[AGENTS.md](AGENTS.md)** - Project guidelines and architecture

## 🎮 Usage Examples

### Start Multiple Vehicles

From the UI, click "Start Vehicle" multiple times, or use IEx:

```elixir
# Start 3 vehicles simultaneously
Truckex.Simulator.Demo.run_multiple(3)

# Custom vehicle with specific interval
Truckex.start_simulator("travel-001", "truck-101", "driver-john", interval: 2_000)
```

### Monitor Events

```elixir
# Subscribe to position updates
Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

# Query stored positions
Truckex.Delivery.TravelStore.all()
```

### Clear All Data

Click "Reset Session" button on the map, or:

```elixir
Truckex.Delivery.TravelStore.clear()
```

## 🏛️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Vehicle Simulator                        │
│  (GenServer - sends GPS positions every 5s)                 │
└────────────────┬────────────────────────────────────────────┘
                 │
                 │ Truckex.register_travel/2
                 ↓
┌─────────────────────────────────────────────────────────────┐
│                   RegisterTravel Use Case                   │
│              (validates and processes events)               │
└────────────────┬────────────────────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────────────────────┐
│                    TravelProducer                           │
│              (GenStage Producer - emits events)             │
└────────────────┬────────────────────────────────────────────┘
                 │
                 ↓
┌─────────────────────────────────────────────────────────────┐
│                    TravelConsumer                           │
│   (GenStage Consumer - stores & broadcasts via PubSub)      │
└────────────────┬────────────────────────────────────────────┘
                 │
                 ├──→ TravelStore (Agent - in-memory storage)
                 │
                 └──→ Phoenix.PubSub ("truck_positions" topic)
                      │
                      ↓
              ┌───────────────────┐
              │   MapLive         │
              │  (LiveView)       │
              └─────────┬─────────┘
                        │
                        ↓
                 JavaScript Hook
                        │
                        ↓
                   Leaflet.js Map
```

## 🧪 Testing

```bash
# Run all tests
mix test

# Run with coverage
mix test --cover

# Run specific test file
mix test test/truckex_web/live/map_live_test.exs
```

## 🛠️ Development

### Code Quality

```bash
# Run all pre-commit checks
mix precommit

# Individual checks
mix format
mix credo
mix dialyzer
```

### Database

```bash
# Create database
mix ecto.create

# Run migrations
mix ecto.migrate

# Reset database
mix ecto.reset
```

## 📦 Tech Stack

- **Backend**: Elixir, Phoenix Framework, Phoenix LiveView
- **Frontend**: Leaflet.js, OpenStreetMap, TailwindCSS
- **Real-time**: Phoenix PubSub, LiveView Streams
- **Concurrency**: GenStage, GenServer, Agent
- **Routing**: OSRM (Open Source Routing Machine)
- **Database**: PostgreSQL (development), In-memory Agent (runtime)

## 🌟 Key Features in Detail

### Live Map Interface

Access at `http://localhost:4000/map`:

- **Header**: Shows active vehicle count and total events
- **Interactive Map**: Pan, zoom, click vehicles for details
- **Vehicle Sidebar**: List of active vehicles with real-time stats
- **Event Log Panel**: Collapsible panel showing event stream
- **Action Buttons**:
  - Start Vehicle - Launch new simulator
  - Reset Session - Clear all data
  - Event Log - Toggle event panel

### Vehicle Focus

Click any vehicle in the sidebar to:
- Center the map on that vehicle
- Zoom to optimal level (16)
- Account for sidebar offset for perfect centering
- Smooth animation

### Event Log

Real-time event descriptions:
- 🆕 New vehicles starting their journey
- 📍 Position updates with coordinates and speed
- Timestamp for each event
- Auto-limited to 50 most recent events

### Realistic Simulation

- 10 predefined routes following real Baton Rouge streets
- OSRM generates 100-300 GPS points per route
- Haversine formula calculates realistic speeds
- Routes include downtown, LSU campus, I-10, and more

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- Phoenix Framework team for LiveView
- OpenStreetMap contributors
- OSRM project for routing services
- Leaflet.js for mapping library

## 📞 Support

For issues and questions, please open an issue on GitHub.

---

**Built with ❤️ using Phoenix LiveView**
