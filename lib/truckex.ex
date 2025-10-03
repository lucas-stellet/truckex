defmodule Truckex do
  @moduledoc """
  Truckex keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  alias Truckex.UseCase.RegisterTravel
  alias Truckex.Simulator.VehicleSimulator

  defdelegate register_travel(travel_id, params), to: RegisterTravel, as: :call

  @doc """
  Starts a vehicle simulator that will travel through Baton Rouge, Louisiana.

  The simulator follows a 173-point route through Baton Rouge covering downtown,
  LSU campus, I-10 interstate, and Mall of Louisiana, taking approximately 14 minutes
  to complete at the default 5-second interval.

  ## Examples

      iex> Truckex.start_simulator("travel-BR-001", "truck-101", "driver-john")
      {:ok, #PID<0.123.0>}

      iex> Truckex.start_simulator("travel-BR-002", "truck-202", "driver-jane", interval: 2_000)
      {:ok, #PID<0.124.0>}

  ## Options

    * `travel_id` - The travel identifier
    * `vehicle_id` - The vehicle identifier
    * `driver_id` - The driver identifier
    * `interval` - Optional. Milliseconds between position updates (default: 5 seconds)

  """
  def start_simulator(travel_id, vehicle_id, driver_id, opts \\ []) do
    VehicleSimulator.start_simulator(
      Keyword.merge(opts,
        travel_id: travel_id,
        vehicle_id: vehicle_id,
        driver_id: driver_id
      )
    )
  end
end
