defmodule ImmoTrack.LoggerServer do
  use GenServer
  require Logger

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{logs: []}, name: __MODULE__)
  end

  def log(level, message) do
    GenServer.cast(__MODULE__, {:log, level, message, DateTime.utc_now()})
  end

  def get_logs(limit \\ 100) do
    GenServer.call(__MODULE__, {:get_logs, limit})
  end

  def clear_logs do
    GenServer.cast(__MODULE__, :clear_logs)
  end

  # Callbacks
  def init(state) do
    Logger.info("LoggerServer started")
    {:ok, state}
  end

  def handle_cast({:log, level, message, timestamp}, %{logs: logs} = state) do
    log_entry = %{level: level, message: message, timestamp: timestamp}
    new_logs = [log_entry | logs] |> Enum.take(1000)  # Garder 1000 logs max
    
    Logger.log(level, message)
    
    {:noreply, %{state | logs: new_logs}}
  end

  def handle_cast(:clear_logs, state) do
    {:noreply, %{state | logs: []}}
  end

  def handle_call({:get_logs, limit}, _from, %{logs: logs} = state) do
    limited_logs = Enum.take(logs, limit)
    {:reply, limited_logs, state}
  end
end