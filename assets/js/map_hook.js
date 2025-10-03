/**
 * MapHook - Leaflet map integration for LiveView
 *
 * Manages a real-time map display showing truck positions in Baton Rouge, LA.
 * Updates markers dynamically based on events from the LiveView server.
 */

const MapHook = {
  mounted() {
    // Initialize the map centered on Baton Rouge, Louisiana
    this.map = L.map(this.el, {
      center: [30.4515, -91.1871], // State Capitol, Baton Rouge
      zoom: 12,
      zoomControl: true
    });

    // Add OpenStreetMap tile layer
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
      maxZoom: 19
    }).addTo(this.map);

    // Store markers and polylines by vehicle_id
    this.markers = {};
    this.polylines = {};
    this.positions = {}; // Store all positions for each vehicle

    // Custom truck icon
    this.truckIcon = L.divIcon({
      className: 'truck-marker',
      html: '<div class="truck-icon">🚚</div>',
      iconSize: [30, 30],
      iconAnchor: [15, 15]
    });

    // Listen for position updates from LiveView
    this.handleEvent("update-position", (payload) => {
      this.updatePosition(payload);
    });

    // Listen for initial positions load
    this.handleEvent("load-positions", (payload) => {
      payload.positions.forEach(pos => this.updatePosition(pos));
    });

    // Listen for clear map event
    this.handleEvent("clear-map", () => {
      console.log("Received clear-map event - clearing all vehicles from map");
      this.clearMap();
    });

    // Listen for focus vehicle event
    this.handleEvent("focus-vehicle", (payload) => {
      this.focusVehicle(payload);
    });

    console.log("MapHook mounted - Leaflet map initialized");
  },

  updatePosition(position) {
    const { vehicle_id, latitude, longitude } = position;

    // Store position history
    if (!this.positions[vehicle_id]) {
      this.positions[vehicle_id] = [];
    }
    this.positions[vehicle_id].push([latitude, longitude]);

    // Create or update marker
    if (this.markers[vehicle_id]) {
      // Update existing marker
      this.markers[vehicle_id].setLatLng([latitude, longitude]);
      this.markers[vehicle_id].getPopup().setContent(this.createPopupContent(position));
    } else {
      // Create new marker
      const marker = L.marker([latitude, longitude], { icon: this.truckIcon })
        .addTo(this.map)
        .bindPopup(this.createPopupContent(position));

      this.markers[vehicle_id] = marker;
    }

    // Update polyline (trail)
    if (this.polylines[vehicle_id]) {
      // Update existing polyline
      this.polylines[vehicle_id].setLatLngs(this.positions[vehicle_id]);
    } else {
      // Create new polyline
      const polyline = L.polyline(this.positions[vehicle_id], {
        color: this.getVehicleColor(vehicle_id),
        weight: 3,
        opacity: 0.7
      }).addTo(this.map);

      this.polylines[vehicle_id] = polyline;
    }

    // Optionally pan to latest position (only if just 1 vehicle)
    if (Object.keys(this.markers).length === 1) {
      this.map.setView([latitude, longitude], this.map.getZoom());
    }
  },

  createPopupContent(position) {
    const { vehicle_id, speed, timestamp, driver_id } = position;
    const speedKmh = speed ? Math.round(speed) : 0;
    const time = new Date(timestamp).toLocaleTimeString();

    return `
      <div class="truck-popup">
        <h3 class="font-bold text-lg">🚚 ${vehicle_id}</h3>
        <p class="text-sm"><strong>Driver:</strong> ${driver_id}</p>
        <p class="text-sm"><strong>Speed:</strong> ${speedKmh} km/h</p>
        <p class="text-sm"><strong>Time:</strong> ${time}</p>
      </div>
    `;
  },

  getVehicleColor(vehicle_id) {
    // Generate consistent color for each vehicle
    const colors = [
      '#3b82f6', // blue
      '#ef4444', // red
      '#10b981', // green
      '#f59e0b', // yellow
      '#8b5cf6', // purple
      '#ec4899', // pink
      '#06b6d4', // cyan
      '#f97316'  // orange
    ];

    // Simple hash to get consistent color index
    const hash = vehicle_id.split('').reduce((acc, char) => acc + char.charCodeAt(0), 0);
    return colors[hash % colors.length];
  },

  clearMap() {
    console.log("clearMap() called");
    console.log("Markers before clear:", Object.keys(this.markers).length);
    console.log("Polylines before clear:", Object.keys(this.polylines).length);

    // Remove all markers from map
    Object.values(this.markers).forEach(marker => {
      this.map.removeLayer(marker);
    });

    // Remove all polylines from map
    Object.values(this.polylines).forEach(polyline => {
      this.map.removeLayer(polyline);
    });

    // Clear all tracking objects
    this.markers = {};
    this.polylines = {};
    this.positions = {};

    console.log("Markers after clear:", Object.keys(this.markers).length);
    console.log("Polylines after clear:", Object.keys(this.polylines).length);

    // Reset map view to Baton Rouge center
    this.map.setView([30.4515, -91.1871], 12);

    console.log("Map cleared - all vehicles removed");
  },

  focusVehicle(payload) {
    const {
      vehicle_id,
      latitude,
      longitude,
      zoom = 16,
      offset_x = 0,
      offset_y = 0,
      animate = true
    } = payload;

    // Set view with specified zoom level
    this.map.setView([latitude, longitude], zoom, {
      animate: animate,
      duration: animate ? 0.5 : 0
    });

    // Apply offset for sidebar compensation
    if (offset_x !== 0 || offset_y !== 0) {
      setTimeout(() => {
        this.map.panBy([offset_x, offset_y], { animate: false });
      }, animate ? 100 : 0);
    }

    // Open the popup if marker exists
    if (this.markers[vehicle_id]) {
      this.markers[vehicle_id].openPopup();
    }

    console.log(`Focused on vehicle: ${vehicle_id} at (${latitude}, ${longitude}) with offset (${offset_x}, ${offset_y})`);
  },

  destroyed() {
    if (this.map) {
      this.map.remove();
    }
    console.log("MapHook destroyed");
  }
};

export default MapHook;
