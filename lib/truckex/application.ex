defmodule Truckex.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TruckexWeb.Telemetry,
      # Truckex.Repo,
      {DNSCluster, query: Application.get_env(:truckex, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Truckex.PubSub},
      # Start a worker by calling: Truckex.Worker.start_link(arg)
      # {Truckex.Worker, arg},
      Truckex.Delivery.TravelStore,
      Truckex.Delivery.TravelProducer,
      Truckex.Delivery.TravelConsumer,
      Truckex.Simulator.SimulatorRegistry,
      # Start to serve requests, typically the last entry
      TruckexWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Truckex.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    TruckexWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
