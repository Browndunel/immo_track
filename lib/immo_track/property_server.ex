defmodule ImmoTrack.PropertyServer do
  use GenServer
  require Logger

  # API Cliente - Une seule fonction start_link
  def start_link(init_args) do
    id = init_args[:id]
    
    # Vérifier que le registry existe avant de démarrer
    try do
      GenServer.start_link(__MODULE__, init_args, name: via_tuple(id))
    rescue
      ArgumentError ->
        Logger.error("Registry :property_registry does not exist")
        {:error, :registry_not_found}
    end
  end

  def get_state(id) do
    GenServer.call(via_tuple(id), :get_state)
  end

  def update_state(id, new_state) do
    GenServer.cast(via_tuple(id), {:update_state, new_state})
  end

  def update_value(id, new_value) do
    GenServer.cast(via_tuple(id), {:update_value, new_value})
  end

  def add_tenant(id, tenant_name) do
    GenServer.cast(via_tuple(id), {:add_tenant, tenant_name})
  end

  def remove_tenant(id) do
    GenServer.cast(via_tuple(id), :remove_tenant)
  end

  # Utilitaires
  defp via_tuple(id) do
    {:via, Registry, {:property_registry, id}}
  end

  def get_pid(id) do
    case Registry.lookup(:property_registry, id) do
      [{pid, _}] -> {:ok, pid}
      [] -> {:error, :not_found}
    end
  end

  # Callbacks GenServer
  def init(%{id: id} = args) do
    Logger.info("PropertyServer started for property #{id}")
    
    # Mettre à jour le cache portfolio
    ImmoTrack.Agents.PortfolioTracker.update_property(id, args)
    
    # Logger l'activité
    owner = Map.get(args, :owner, "unknown")
    ImmoTrack.Agents.ActivityLog.log(owner, "Bien #{id} créé - #{args[:address]}")
    
    {:ok, args}
  end

  def handle_call(:get_state, _from, state) do
    {:reply, state, state}
  end

  def handle_cast({:update_state, new_state}, state) do
    updated_state = Map.put(state, :state, new_state)
    
    # Mettre à jour le portfolio tracker
    ImmoTrack.Agents.PortfolioTracker.update_property(state.id, updated_state)
    
    # Logger l'activité
    owner = Map.get(state, :owner, "unknown")
    ImmoTrack.Agents.ActivityLog.log(owner, "État bien #{state.id} changé: #{new_state}")
    
    Logger.info("Property #{state.id} state changed to #{new_state}")
    
    # Simuler notification asynchrone
    Task.start(fn ->
      :timer.sleep(1000)
      Logger.info("📧 Email notification sent for property #{state.id} state change")
    end)
    
    {:noreply, updated_state}
  end

  def handle_cast({:update_value, new_value}, state) do
    updated_state = Map.put(state, :value, new_value)
    
    # Mettre à jour le portfolio tracker
    ImmoTrack.Agents.PortfolioTracker.update_property(state.id, updated_state)
    
    # Logger l'activité
    owner = Map.get(state, :owner, "unknown")
    ImmoTrack.Agents.ActivityLog.log(owner, "Valeur bien #{state.id} changée: #{new_value}€")
    
    {:noreply, updated_state}
  end

  def handle_cast({:add_tenant, tenant_name}, state) do
    updated_state = state
    |> Map.put(:tenant, tenant_name)
    |> Map.put(:state, "occupe")
    
    # Mettre à jour le portfolio tracker
    ImmoTrack.Agents.PortfolioTracker.update_property(state.id, updated_state)
    
    # Logger l'activité
    owner = Map.get(state, :owner, "unknown")
    ImmoTrack.Agents.ActivityLog.log(owner, "Locataire ajouté au bien #{state.id}: #{tenant_name}")
    
    {:noreply, updated_state}
  end

  def handle_cast(:remove_tenant, state) do
    updated_state = state
    |> Map.delete(:tenant)
    |> Map.put(:state, "libre")
    
    # Mettre à jour le portfolio tracker
    ImmoTrack.Agents.PortfolioTracker.update_property(state.id, updated_state)
    
    # Logger l'activité
    owner = Map.get(state, :owner, "unknown")
    ImmoTrack.Agents.ActivityLog.log(owner, "Locataire retiré du bien #{state.id}")
    
    {:noreply, updated_state}
  end

  def terminate(reason, state) do
    Logger.warning("PropertyServer #{state.id} terminating: #{inspect(reason)}")
    :ok
  end
end