defmodule ImmoTrack.Controller do
  require Logger
  alias ImmoTrack.{PropertySupervisor, PropertyServer}
  alias ImmoTrack.Agents.{PortfolioTracker, ActivityLog}

  # Gestion d'erreurs avec with
  def create_property(args) do
    with {:ok, validated_args} <- validate_property_args(args),
         {:ok, _pid} <- PropertySupervisor.start_property(validated_args) do
      {:ok, "Property #{validated_args[:id]} created successfully"}
    else
      {:error, :already_exists} -> 
        {:error, "Property with this ID already exists"}
      {:error, :invalid_args} -> 
        {:error, "Invalid property arguments provided"}
      {:error, reason} -> 
        Logger.error("Failed to create property: #{inspect(reason)}")
        {:error, "Failed to create property: #{inspect(reason)}"}
    end
  end

  def get_property(id) do
    with {:ok, _pid} <- PropertyServer.get_pid(id),
         state when not is_nil(state) <- PropertyServer.get_state(id) do
      {:ok, state}
    else
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      nil -> {:error, "Property #{id} not found"}
      error -> {:error, "Error retrieving property: #{inspect(error)}"}
    end
  end

  def update_property_state(id, new_state) do
    valid_states = ["libre", "occupe", "en_travaux"]
    
    with true <- new_state in valid_states,
         {:ok, _pid} <- PropertyServer.get_pid(id) do
      PropertyServer.update_state(id, new_state)
      {:ok, "Property #{id} state updated to #{new_state}"}
    else
      false -> {:error, "Invalid state. Must be one of: #{Enum.join(valid_states, ", ")}"}
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      error -> {:error, "Error updating property: #{inspect(error)}"}
    end
  end

  def update_property_value(id, new_value) do
    with true <- is_integer(new_value) and new_value > 0,
         {:ok, _pid} <- PropertyServer.get_pid(id) do
      PropertyServer.update_value(id, new_value)
      {:ok, "Property #{id} value updated to #{new_value}€"}
    else
      false -> {:error, "Value must be a positive integer"}
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      error -> {:error, "Error updating property value: #{inspect(error)}"}
    end
  end

  def add_tenant(id, tenant_name) do
    with true <- is_binary(tenant_name) and String.length(tenant_name) > 0,
         {:ok, _pid} <- PropertyServer.get_pid(id) do
      PropertyServer.add_tenant(id, tenant_name)
      {:ok, "Tenant #{tenant_name} added to property #{id}"}
    else
      false -> {:error, "Tenant name must be a non-empty string"}
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      error -> {:error, "Error adding tenant: #{inspect(error)}"}
    end
  end

  def remove_tenant(id) do
    with {:ok, _pid} <- PropertyServer.get_pid(id) do
      PropertyServer.remove_tenant(id)
      {:ok, "Tenant removed from property #{id}"}
    else
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      error -> {:error, "Error removing tenant: #{inspect(error)}"}
    end
  end

  def list_properties do
    try do
      properties = PortfolioTracker.list_all()
      {:ok, properties}
    rescue
      error -> 
        Logger.error("Error listing properties: #{inspect(error)}")
        {:error, "Error retrieving properties list"}
    end
  end

  def get_portfolio_stats do
    try do
      stats = PortfolioTracker.get_stats()
      {:ok, stats}
    rescue
      error ->
        Logger.error("Error getting portfolio stats: #{inspect(error)}")
        {:error, "Error retrieving portfolio statistics"}
    end
  end

  def get_activity_log(owner \\ nil) do
    try do
      logs = if owner, do: ActivityLog.get_log(owner), else: ActivityLog.get_all_logs()
      {:ok, logs}
    rescue
      error ->
        Logger.error("Error getting activity log: #{inspect(error)}")
        {:error, "Error retrieving activity log"}
    end
  end

  def delete_property(id) do
    with {:ok, _pid} <- PropertyServer.get_pid(id),
         :ok <- PropertySupervisor.stop_property(id) do
      {:ok, "Property #{id} deleted successfully"}
    else
      {:error, :not_found} -> {:error, "Property #{id} not found"}
      error -> {:error, "Error deleting property: #{inspect(error)}"}
    end
  end

  # Fonctions utilitaires privées
  defp validate_property_args(args) do
    required_fields = [:id, :address, :value, :owner]
    
    with true <- is_map(args),
         true <- Enum.all?(required_fields, &Map.has_key?(args, &1)),
         true <- is_integer(args[:value]) and args[:value] > 0,
         true <- is_binary(args[:address]) and String.length(args[:address]) > 0 do
      validated_args = args
      |> Map.put_new(:state, "libre")
      |> Map.put_new(:type, "appartement")
      
      {:ok, validated_args}
    else
      false -> {:error, :invalid_args}
    end
  end
end