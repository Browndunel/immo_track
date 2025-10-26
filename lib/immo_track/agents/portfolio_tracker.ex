defmodule ImmoTrack.Agents.PortfolioTracker do
  use Agent

  def start_link(_opts) do
    Agent.start_link(fn -> %{} end, name: __MODULE__)
  end

  def update_property(id, info) do
    Agent.update(__MODULE__, &Map.put(&1, id, info))
  end

  def get_property(id) do
    Agent.get(__MODULE__, &Map.get(&1, id))
  end

  def list_all do
    Agent.get(__MODULE__, & &1)
  end

  def remove_property(id) do
    Agent.update(__MODULE__, &Map.delete(&1, id))
  end

  def get_stats do
    Agent.get(__MODULE__, fn portfolio ->
      properties = Map.values(portfolio)
      total_count = length(properties)
      
      by_state = Enum.group_by(properties, & &1[:state])
      
      total_value = properties
      |> Enum.map(& &1[:value] || 0)
      |> Enum.sum()

      %{
        total_count: total_count,
        total_value: total_value,
        libre: length(Map.get(by_state, "libre", [])),
        occupe: length(Map.get(by_state, "occupe", [])),
        en_travaux: length(Map.get(by_state, "en_travaux", []))
      }
    end)
    end
    
  # Ajouter ces fonctions à PortfolioTracker
def clear_all do
  Agent.update(__MODULE__, fn _ -> %{} end)
end

def property_exists?(id) do
  Agent.get(__MODULE__, &Map.has_key?(&1, id))
end

def get_properties_by_owner(owner_name) do
  Agent.get(__MODULE__, fn portfolio ->
    portfolio
    |> Enum.filter(fn {_id, property} -> 
       property[:owner] == owner_name 
    end)
    |> Enum.into(%{})
  end)
end
end