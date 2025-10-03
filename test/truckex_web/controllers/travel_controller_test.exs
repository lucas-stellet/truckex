defmodule TruckexWeb.TravelControllerTest do
  use TruckexWeb.ConnCase, async: false

  alias Truckex.Delivery.TravelStore

  setup do
    # Clear the store before each test
    TravelStore.clear()

    # Subscribe to PubSub to verify broadcasts
    Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

    :ok
  end

  describe "POST /travel/events/:travel_id" do
    test "registers a valid travel position and broadcasts it", %{conn: conn} do
      travel_id = "travel-123"

      params = %{
        "vehicle_id" => "truck-456",
        "driver_id" => "driver-789",
        "latitude" => -23.5505,
        "longitude" => -46.6333,
        "speed" => 80.5,
        "timestamp" => "2025-10-03T10:30:00Z"
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      # Assert HTTP response
      assert %{"success" => true, "event_id" => event_id, "message" => message} =
               json_response(conn, 201)

      assert is_binary(event_id)
      assert message == "Position registered successfully"

      # Wait for GenStage to process the event
      Process.sleep(100)

      # Assert event was stored
      stored_events = TravelStore.get(travel_id)
      assert length(stored_events) == 1
      [stored_event] = stored_events

      assert stored_event.id == event_id
      assert stored_event.travel_id == travel_id
      assert stored_event.vehicle_id == "truck-456"
      assert stored_event.driver_id == "driver-789"
      assert stored_event.latitude == -23.5505
      assert stored_event.longitude == -46.6333
      assert stored_event.speed == 80.5

      # Assert broadcast was sent
      assert_received {:position_update, broadcasted_event}
      assert broadcasted_event.id == event_id
      assert broadcasted_event.travel_id == travel_id
    end

    test "registers position without optional fields", %{conn: conn} do
      travel_id = "travel-456"

      params = %{
        "vehicle_id" => "truck-111",
        "driver_id" => "driver-222",
        "latitude" => -22.9068,
        "longitude" => -43.1729
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      assert %{"success" => true} = json_response(conn, 201)

      # Wait for GenStage
      Process.sleep(100)

      stored_events = TravelStore.get(travel_id)
      assert length(stored_events) == 1
      [stored_event] = stored_events

      assert stored_event.speed == nil
      assert %DateTime{} = stored_event.timestamp
    end

    test "returns error for missing required fields", %{conn: conn} do
      travel_id = "travel-789"

      params = %{
        "vehicle_id" => "truck-999"
        # missing driver_id, latitude, longitude
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      assert %{"success" => false, "errors" => errors} = json_response(conn, 422)

      assert Map.has_key?(errors, "driver_id")
      assert Map.has_key?(errors, "latitude")
      assert Map.has_key?(errors, "longitude")
    end

    test "returns error for invalid latitude", %{conn: conn} do
      travel_id = "travel-invalid"

      params = %{
        "vehicle_id" => "truck-999",
        "driver_id" => "driver-999",
        "latitude" => 100.0,
        "longitude" => -46.6333
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      assert %{"success" => false, "errors" => errors} = json_response(conn, 422)
      assert Map.has_key?(errors, "latitude")
    end

    test "returns error for invalid longitude", %{conn: conn} do
      travel_id = "travel-invalid"

      params = %{
        "vehicle_id" => "truck-999",
        "driver_id" => "driver-999",
        "latitude" => -23.5505,
        "longitude" => 200.0
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      assert %{"success" => false, "errors" => errors} = json_response(conn, 422)
      assert Map.has_key?(errors, "longitude")
    end

    test "returns error for negative speed", %{conn: conn} do
      travel_id = "travel-invalid"

      params = %{
        "vehicle_id" => "truck-999",
        "driver_id" => "driver-999",
        "latitude" => -23.5505,
        "longitude" => -46.6333,
        "speed" => -10.0
      }

      conn = post(conn, ~p"/travel/events/#{travel_id}", params)

      assert %{"success" => false, "errors" => errors} = json_response(conn, 422)
      assert Map.has_key?(errors, "speed")
    end

    test "processes multiple events for the same travel", %{conn: conn} do
      travel_id = "travel-multi"

      params1 = %{
        "vehicle_id" => "truck-111",
        "driver_id" => "driver-111",
        "latitude" => -23.5505,
        "longitude" => -46.6333
      }

      params2 = %{
        "vehicle_id" => "truck-111",
        "driver_id" => "driver-111",
        "latitude" => -23.5506,
        "longitude" => -46.6334
      }

      post(conn, ~p"/travel/events/#{travel_id}", params1)
      post(conn, ~p"/travel/events/#{travel_id}", params2)

      # Wait for GenStage
      Process.sleep(100)

      stored_events = TravelStore.get(travel_id)
      assert length(stored_events) == 2
    end
  end
end
