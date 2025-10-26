defmodule ImmoTrack.Demo do
  require Logger

  def create_sample_properties(count \\ 5) do
    Logger.info("Creating #{count} sample properties using spawn...")
    
    # Utiliser spawn pour créer les propriétés en parallèle
    tasks = Enum.map(1..count, fn i ->
      spawn(fn ->
        property_info = %{
          id: i,
          address: "Rue de la Paix #{i}, Paris",
          value: 1000 + (i * 100),
          state: Enum.random(["libre", "occupe", "en_travaux"]),
          owner: "Propriétaire #{i}",
          type: Enum.random(["appartement", "maison", "studio"])
        }
        
        case ImmoTrack.PropertySupervisor.start_property(property_info) do
          {:ok, _pid} -> 
            Logger.info(" Property #{i} created successfully")
            
            # Simuler quelques actions aléatoires
            :timer.sleep(Enum.random(100..500))
            
            if Enum.random([true, false]) do
              new_value = property_info.value + Enum.random(-200..300)
              ImmoTrack.PropertyServer.update_value(i, new_value)
            end
            
          {:error, reason} -> 
            Logger.error(" Failed to create property #{i}: #{inspect(reason)}")
        end
      end)
    end)
    
    # Attendre que tous les processus se terminent
    Enum.each(tasks, fn task_pid ->
      ref = Process.monitor(task_pid)
      receive do
        {:DOWN, ^ref, :process, ^task_pid, _reason} -> :ok
      after
        5000 -> Logger.warning("Timeout waiting for property creation task")
      end
    end)
    
    Logger.info("Sample properties creation completed")
  end

  def simulate_activity do
    Logger.info("Starting activity simulation...")
    
    properties = ImmoTrack.PropertySupervisor.list_properties()
    
    if length(properties) > 0 do
      # Spawn 3 processus pour simuler différentes activités
      spawn(fn -> simulate_state_changes(properties) end)
      spawn(fn -> simulate_tenant_management(properties) end)
      spawn(fn -> simulate_value_updates(properties) end)
    else
      Logger.warning("No properties found for activity simulation")
    end
  end

  defp simulate_state_changes(properties) do
    Enum.each(properties, fn property ->
      :timer.sleep(Enum.random(1000..3000))
      
      new_state = case property.state do
        "libre" -> Enum.random(["occupe", "en_travaux"])
        "occupe" -> Enum.random(["libre", "en_travaux"])
        "en_travaux" -> Enum.random(["libre", "occupe"])
        _ -> "libre"
      end
      
      ImmoTrack.PropertyServer.update_state(property.id, new_state)
      Logger.info(" Property #{property.id} state changed to #{new_state}")
    end)
  end

  defp simulate_tenant_management(properties) do
    libre_properties = Enum.filter(properties, &(&1.state == "libre"))
    
    Enum.each(libre_properties, fn property ->
      :timer.sleep(Enum.random(2000..4000))
      
      if Enum.random([true, false, false]) do  # 33% chance
        tenant_name = "Locataire #{Enum.random(100..999)}"
        ImmoTrack.PropertyServer.add_tenant(property.id, tenant_name)
        Logger.info(" Tenant added to property #{property.id}: #{tenant_name}")
      end
    end)
  end

  defp simulate_value_updates(properties) do
    Enum.each(properties, fn property ->
      :timer.sleep(Enum.random(1500..3500))
      
      if Enum.random([true, false, false, false]) do  # 25% chance
        change = Enum.random(-100..200)
        new_value = max(property.value + change, 500)  # Minimum 500€
        ImmoTrack.PropertyServer.update_value(property.id, new_value)
        Logger.info(" Property #{property.id} value updated to #{new_value}€")
      end
    end)
  end
end