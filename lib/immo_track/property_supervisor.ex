defmodule ImmoTrack.PropertySupervisor do
  use DynamicSupervisor
  require Logger

  def start_link(_opts) do
    DynamicSupervisor.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  def init(:ok) do
    DynamicSupervisor.init(strategy: :one_for_one)
  end

  def start_property(property_info) do
    child_spec = {ImmoTrack.PropertyServer, property_info}
    
    case DynamicSupervisor.start_child(__MODULE__, child_spec) do
      {:ok, pid} -> 
        Logger.info("Property #{property_info[:id]} started successfully")
        {:ok, pid}
      {:error, {:already_started, _pid}} -> 
        Logger.warning("Property #{property_info[:id]} already exists")
        {:error, :already_exists}
      {:error, reason} -> 
        Logger.error("Failed to start property #{property_info[:id]}: #{inspect(reason)}")
        {:error, reason}
    end
  end

  def stop_property(id) do
    case ImmoTrack.PropertyServer.get_pid(id) do
      {:ok, pid} ->
        DynamicSupervisor.terminate_child(__MODULE__, pid)
        ImmoTrack.Agents.PortfolioTracker.remove_property(id)
        Logger.info("Property #{id} stopped")
        :ok
      {:error, :not_found} ->
        {:error, :not_found}
    end
  end

  def list_properties do
    DynamicSupervisor.which_children(__MODULE__)
    |> Enum.map(fn {_, pid, _, _} ->
      GenServer.call(pid, :get_state)
    end)
  end

  def count_properties do
    DynamicSupervisor.count_children(__MODULE__)
  end
end