defmodule Truckex.Simulator.Demo do
  @moduledoc """
  Demo functions to test the vehicle simulator.

  ## Usage in IEx

      # Start the Phoenix server first
      mix phx.server

      # In another terminal, start IEx
      iex -S mix

      # Run the demo
      iex> Truckex.Simulator.Demo.run()

      # Or start a custom simulator with faster interval
      iex> Truckex.Simulator.Demo.run_fast()

      # Or start multiple vehicles
      iex> Truckex.Simulator.Demo.run_multiple()
  """

  @doc """
  Runs a demo simulation with default settings (5s interval).
  """
  def run do
    travel_id = "travel-BR-#{:rand.uniform(1000)}"
    vehicle_id = "truck-#{:rand.uniform(999)}"
    driver_id = "driver-#{:rand.uniform(99)}"

    IO.puts("""

    Starting vehicle simulator demo...
    ====================================
    Travel ID: #{travel_id}
    Vehicle ID: #{vehicle_id}
    Driver ID: #{driver_id}
    Interval: 5 seconds
    Duration: ~14 minutes
    Route: 173 points through Baton Rouge

    Check the logs to see position updates.
    Subscribe to PubSub to receive real-time updates:

      Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

    """)

    Truckex.start_simulator(travel_id, vehicle_id, driver_id)
  end

  @doc """
  Runs a demo simulation with faster interval (2s) for quick testing.
  """
  def run_fast do
    travel_id = "travel-BR-fast-#{:rand.uniform(1000)}"
    vehicle_id = "truck-fast-#{:rand.uniform(999)}"
    driver_id = "driver-#{:rand.uniform(99)}"

    IO.puts("""

    Starting FAST vehicle simulator demo...
    ========================================
    Travel ID: #{travel_id}
    Vehicle ID: #{vehicle_id}
    Driver ID: #{driver_id}
    Interval: 2 seconds
    Duration: ~6 minutes

    """)

    Truckex.start_simulator(travel_id, vehicle_id, driver_id, interval: 2_000)
  end

  @doc """
  Starts multiple vehicle simulators simultaneously.
  """
  def run_multiple(count \\ 3) do
    travel_base = "travel-BR-multi-#{:rand.uniform(1000)}"

    IO.puts("""

    Starting #{count} vehicle simulators...
    =======================================
    """)

    pids =
      for i <- 1..count do
        travel_id = "#{travel_base}-#{i}"
        vehicle_id = "truck-#{:rand.uniform(999)}"
        driver_id = "driver-#{:rand.uniform(99)}"

        {:ok, pid} = Truckex.start_simulator(travel_id, vehicle_id, driver_id, interval: 10_000)

        IO.puts("  [#{i}] Started: #{vehicle_id} (#{travel_id})")

        pid
      end

    IO.puts("\nAll simulators started! PIDs: #{inspect(pids)}\n")

    pids
  end

  @doc """
  Subscribes to the truck positions PubSub topic and prints received events.
  Run this in IEx and then start simulators to see live updates.
  """
  def subscribe_and_watch do
    Phoenix.PubSub.subscribe(Truckex.PubSub, "truck_positions")

    IO.puts("""

    Subscribed to truck_positions topic!
    Waiting for position updates...
    (You'll see them appear as they're broadcast)

    """)

    watch_loop()
  end

  defp watch_loop do
    receive do
      {:position_update, event} ->
        IO.puts("""
        📍 Position Update Received:
           Travel: #{event.travel_id}
           Vehicle: #{event.vehicle_id}
           Location: #{event.latitude}, #{event.longitude}
           Speed: #{Float.round(event.speed || 0.0, 1)} km/h
           Time: #{event.timestamp}
        """)

        watch_loop()
    end
  end
end
