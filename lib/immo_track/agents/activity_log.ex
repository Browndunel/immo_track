defmodule ImmoTrack.Agents.ActivityLog do
  use Agent
  require Logger

  def start_link(_opts) do
    Agent.start_link(fn -> %{} end, name: __MODULE__)
  end

  def log(owner, action) do
    timestamp = DateTime.utc_now()
    log_entry = %{action: action, timestamp: timestamp}
    
    Agent.update(__MODULE__, fn state ->
      Map.update(state, owner, [log_entry], fn existing_logs ->
        [log_entry | existing_logs]
        |> Enum.take(50)  # Garder seulement les 50 dernières actions
      end)
    end)
    
    Logger.info("Activity logged for #{owner}: #{action}")
  end

  def get_log(owner) do
    Agent.get(__MODULE__, &Map.get(&1, owner, []))
  end

  def get_all_logs do
    Agent.get(__MODULE__, & &1)
  end

  def clear_log(owner) do
    Agent.update(__MODULE__, &Map.delete(&1, owner))
  end
end