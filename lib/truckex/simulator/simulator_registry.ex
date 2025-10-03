defmodule Truckex.Simulator.SimulatorRegistry do
  @moduledoc """
  Manages active vehicle simulator processes.
  Tracks running simulators and provides functions to stop them.
  """

  use GenServer
  require Logger

  # Client API

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  @doc """
  Registers a simulator process.
  """
  def register(pid, vehicle_id) do
    GenServer.call(__MODULE__, {:register, pid, vehicle_id})
  end

  @doc """
  Unregisters a simulator process.
  """
  def unregister(pid) do
    GenServer.call(__MODULE__, {:unregister, pid})
  end

  @doc """
  Returns all active simulator PIDs.
  """
  def all_pids do
    GenServer.call(__MODULE__, :all_pids)
  end

  @doc """
  Returns count of active simulators.
  """
  def count do
    GenServer.call(__MODULE__, :count)
  end

  @doc """
  Stops all active simulators.
  Returns the number of simulators stopped.
  """
  def stop_all do
    GenServer.call(__MODULE__, :stop_all)
  end

  # Server Callbacks

  @impl true
  def init(_opts) do
    {:ok, %{}}
  end

  @impl true
  def handle_call({:register, pid, vehicle_id}, _from, state) do
    # Monitor the process so we can clean up if it crashes
    ref = Process.monitor(pid)
    new_state = Map.put(state, pid, %{vehicle_id: vehicle_id, ref: ref})
    {:reply, :ok, new_state}
  end

  @impl true
  def handle_call({:unregister, pid}, _from, state) do
    new_state =
      case Map.get(state, pid) do
        %{ref: ref} ->
          Process.demonitor(ref, [:flush])
          Map.delete(state, pid)

        nil ->
          state
      end

    {:reply, :ok, new_state}
  end

  @impl true
  def handle_call(:all_pids, _from, state) do
    pids = Map.keys(state)
    {:reply, pids, state}
  end

  @impl true
  def handle_call(:count, _from, state) do
    {:reply, map_size(state), state}
  end

  @impl true
  def handle_call(:stop_all, _from, state) do
    pids = Map.keys(state)
    count = length(pids)

    # Stop all simulators
    Enum.each(pids, fn pid ->
      if Process.alive?(pid) do
        Process.exit(pid, :shutdown)
      end
    end)

    # Demonitor all processes
    Enum.each(state, fn {_pid, %{ref: ref}} ->
      Process.demonitor(ref, [:flush])
    end)

    Logger.info("Stopped #{count} vehicle simulators")

    {:reply, count, %{}}
  end

  @impl true
  def handle_info({:DOWN, ref, :process, pid, _reason}, state) do
    # Process died, clean it up from registry
    new_state =
      case Map.get(state, pid) do
        %{ref: ^ref, vehicle_id: vehicle_id} ->
          Logger.debug("Simulator #{vehicle_id} (#{inspect(pid)}) terminated, removing from registry")
          Map.delete(state, pid)

        _ ->
          state
      end

    {:noreply, new_state}
  end
end
