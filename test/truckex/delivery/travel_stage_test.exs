defmodule Truckex.Delivery.TravelStageTest do
  use ExUnit.Case, async: false

  alias Truckex.Delivery.{TravelProducer, TravelStore}

  setup do
    # Clear the store before each test
    TravelStore.clear()

    # Subscribe to PubSub to verify broadcasts
    Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

    :ok
  end

  describe "GenStage Producer/Consumer flow" do
    test "producer accepts events and consumer processes them" do
      event = %{
        id: Ecto.UUID.generate(),
        travel_id: "travel-test",
        vehicle_id: "truck-test",
        driver_id: "driver-test",
        latitude: -23.5505,
        longitude: -46.6333,
        speed: 75.0,
        timestamp: DateTime.utc_now(),
        inserted_at: DateTime.utc_now()
      }

      # Push event to producer
      :ok = TravelProducer.push(event)

      # Wait for consumer to process
      Process.sleep(100)

      # Verify event was stored
      stored_events = TravelStore.get("travel-test")
      assert length(stored_events) == 1
      [stored_event] = stored_events
      assert stored_event.id == event.id

      # Verify broadcast was sent
      assert_received {:position_update, broadcasted_event}
      assert broadcasted_event.id == event.id
    end

    test "processes multiple events in order" do
      events =
        Enum.map(1..5, fn i ->
          %{
            id: Ecto.UUID.generate(),
            travel_id: "travel-batch",
            vehicle_id: "truck-#{i}",
            driver_id: "driver-#{i}",
            latitude: -23.5505 + i * 0.001,
            longitude: -46.6333 + i * 0.001,
            speed: 70.0 + i,
            timestamp: DateTime.utc_now(),
            inserted_at: DateTime.utc_now()
          }
        end)

      # Push all events
      Enum.each(events, &TravelProducer.push/1)

      # Wait for consumer to process all
      Process.sleep(200)

      # Verify all events were stored
      stored_events = TravelStore.get("travel-batch")
      assert length(stored_events) == 5

      # Verify all broadcasts were sent
      Enum.each(events, fn _event ->
        assert_received {:position_update, broadcasted_event}
        assert broadcasted_event.travel_id == "travel-batch"
      end)
    end

    test "handles events for different travels independently" do
      event1 = %{
        id: Ecto.UUID.generate(),
        travel_id: "travel-A",
        vehicle_id: "truck-A",
        driver_id: "driver-A",
        latitude: -23.5505,
        longitude: -46.6333,
        speed: 80.0,
        timestamp: DateTime.utc_now(),
        inserted_at: DateTime.utc_now()
      }

      event2 = %{
        id: Ecto.UUID.generate(),
        travel_id: "travel-B",
        vehicle_id: "truck-B",
        driver_id: "driver-B",
        latitude: -22.9068,
        longitude: -43.1729,
        speed: 90.0,
        timestamp: DateTime.utc_now(),
        inserted_at: DateTime.utc_now()
      }

      TravelProducer.push(event1)
      TravelProducer.push(event2)

      Process.sleep(100)

      # Verify events are stored separately by travel_id
      assert length(TravelStore.get("travel-A")) == 1
      assert length(TravelStore.get("travel-B")) == 1

      # Verify both broadcasts
      assert_received {:position_update, %{travel_id: "travel-A"}}
      assert_received {:position_update, %{travel_id: "travel-B"}}
    end
  end
end
