defmodule ImmoTrack.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ImmoTrackWeb.Telemetry,
      ImmoTrack.Repo,
      {DNSCluster, query: Application.get_env(:immo_track, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ImmoTrack.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: ImmoTrack.Finch},
      # Start a worker by calling: ImmoTrack.Worker.start_link(arg)
      # {ImmoTrack.Worker, arg},
      # Start to serve requests, typically the last entry

      {Registry, keys: :unique, name: :property_registry},

      # web
      ImmoTrackWeb.Endpoint,

      #Nos agents
      ImmoTrack.Agents.ActivityLog,
      ImmoTrack.Agents.PortfolioTracker,

      #Logger personnalisé
      ImmoTrack.LoggerServer,

      #superviseurs dynamique pour les biens
      ImmoTrack.PropertySupervisor
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ImmoTrack.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ImmoTrackWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
