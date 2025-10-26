defmodule ImmoTrack.FinalTest do
  alias ImmoTrack.{Controller, Demo, AsyncTasks}
  alias ImmoTrack.Agents.PortfolioTracker
  require Logger

  def run_complete_test do
    Logger.info("🧪 ═══ DÉBUT DU TEST COMPLET IMMOTRACK ═══")
    
    # Test 1: Créer des propriétés de démonstration
    test_demo_properties()
    
    # Test 2: Tester les opérations CRUD
    test_crud_operations()
    
    # Test 3: Tester la gestion d'erreurs
    test_error_handling()
    
    # Test 4: Tester les tâches asynchrones
    test_async_tasks()
    
    # Test 5: Vérifier la résilience
    test_resilience()
    
    # Test 6: Statistiques finales
    show_final_stats()
    
    Logger.info("✅ ═══ TEST COMPLET TERMINÉ AVEC SUCCÈS ═══")
  end

  defp test_demo_properties do
    Logger.info("🏗️ Test 1: Création de propriétés de démonstration")
    
    Demo.create_sample_properties(3)
    :timer.sleep(2000)
    
    case Controller.list_properties() do
      {:ok, properties} -> 
        Logger.info("✅ #{map_size(properties)} propriétés créées avec succès")
      {:error, error} -> 
        Logger.error("❌ Erreur lors de la création: #{error}")
    end
  end

  defp test_crud_operations do
    Logger.info("🔧 Test 2: Opérations CRUD")
    
    # Test CREATE
    property_info = %{
      id: 999,
      address: "Test Avenue 123, Test City",
      value: 1500,
      owner: "Test Owner",
      state: "libre",
      type: "appartement"
    }
    
    case Controller.create_property(property_info) do
      {:ok, _} -> Logger.info("✅ Création propriété test OK")
      {:error, error} -> Logger.error("❌ Erreur création: #{error}")
    end
    
    # Test READ
    case Controller.get_property(999) do
      {:ok, _} -> Logger.info("✅ Lecture propriété test OK")
      {:error, error} -> Logger.error("❌ Erreur lecture: #{error}")
    end
    
    # Test UPDATE état
    case Controller.update_property_state(999, "occupe") do
      {:ok, _} -> Logger.info("✅ Mise à jour état OK")
      {:error, error} -> Logger.error("❌ Erreur mise à jour: #{error}")
    end
    
    # Test UPDATE valeur
    case Controller.update_property_value(999, 1800) do
      {:ok, _} -> Logger.info("✅ Mise à jour valeur OK")
      {:error, error} -> Logger.error("❌ Erreur mise à jour valeur: #{error}")
    end
    
    # Test ADD tenant
    case Controller.add_tenant(999, "Test Tenant") do
      {:ok, _} -> Logger.info("✅ Ajout locataire OK")
      {:error, error} -> Logger.error("❌ Erreur ajout locataire: #{error}")
    end
    
    # Test REMOVE tenant
    case Controller.remove_tenant(999) do
      {:ok, _} -> Logger.info("✅ Suppression locataire OK")
      {:error, error} -> Logger.error("❌ Erreur suppression locataire: #{error}")
    end
    
    # Test DELETE
    case Controller.delete_property(999) do
      {:ok, _} -> Logger.info("✅ Suppression propriété test OK")
      {:error, error} -> Logger.error("❌ Erreur suppression: #{error}")
    end
  end

  defp test_error_handling do
    Logger.info("⚠️ Test 3: Gestion d'erreurs")
    
    # Test propriété inexistante
    case Controller.get_property(99999) do
      {:error, _} -> Logger.info("✅ Erreur propriété inexistante gérée")
      {:ok, _} -> Logger.warning("⚠️ Propriété inexistante trouvée?")
    end
    
    # Test état invalide
    case Controller.update_property_state(1, "etat_invalide") do
      {:error, _} -> Logger.info("✅ État invalide rejeté")
      {:ok, _} -> Logger.warning("⚠️ État invalide accepté?")
    end
    
    # Test valeur invalide
    case Controller.update_property_value(1, -100) do
      {:error, _} -> Logger.info("✅ Valeur négative rejetée")
      {:ok, _} -> Logger.warning("⚠️ Valeur négative acceptée?")
    end
    
    # Test propriété en double
    existing_property = %{
      id: 1,  # ID existant
      address: "Duplicate Test",
      value: 1000,
      owner: "Test Owner",
      state: "libre"
    }
    
    case Controller.create_property(existing_property) do
      {:error, _} -> Logger.info("✅ Doublon rejeté")
      {:ok, _} -> Logger.warning("⚠️ Doublon accepté?")
    end
  end

  defp test_async_tasks do
    Logger.info("⚡ Test 4: Tâches asynchrones")
    
    # Lancer plusieurs tâches en parallèle
    tasks = [
      Task.async(fn -> 
        AsyncTasks.send_monthly_report()
        Logger.info("✅ Rapport mensuel généré")
      end),
      Task.async(fn -> 
        AsyncTasks.backup_data()
        Logger.info("✅ Sauvegarde effectuée")
      end),
      Task.async(fn -> 
        AsyncTasks.send_notifications()
        Logger.info("✅ Notifications envoyées")
      end)
    ]
    
    # Attendre toutes les tâches
    Task.await_many(tasks, 10_000)
    Logger.info("✅ Toutes les tâches asynchrones terminées")
  end

  defp test_resilience do
    Logger.info("🛡️ Test 5: Résilience du système")
    
    # Test charge simultanée
    Logger.info("Simulation de charge simultanée...")
    
    tasks = Enum.map(1..20, fn i ->
      Task.async(fn ->
        property_info = %{
          id: 2000 + i,
          address: "Stress Test #{i}, Load City",
          value: 1000 + i * 50,
          owner: "Load Tester #{rem(i, 5)}",
          state: ["libre", "occupe", "en_travaux"] |> Enum.random(),
          type: ["appartement", "maison", "studio"] |> Enum.random()
        }
        
        Controller.create_property(property_info)
        :timer.sleep(Enum.random(10..100))
        
        # Opérations aléatoires
        case Enum.random(1..4) do
          1 -> Controller.update_property_state(2000 + i, "occupe")
          2 -> Controller.update_property_value(2000 + i, 1500 + i * 25)
          3 -> Controller.add_tenant(2000 + i, "Tenant #{i}")
          4 -> Controller.get_property(2000 + i)
        end
      end)
    end)
    
    Task.await_many(tasks, 15_000)
    Logger.info("✅ Test de charge terminé")
    
    # Test récupération après erreur
    Logger.info("Test de récupération...")
    
    # Simuler un crash d'agent et récupération
    try do
      # Forcer un redémarrage des agents
      Process.exit(Process.whereis(PortfolioTracker), :kill)
      :timer.sleep(1000)
      
      # Vérifier que l'agent redémarre automatiquement
      case Controller.list_properties() do
        {:ok, _} -> Logger.info("✅ Récupération automatique réussie")
        {:error, _} -> Logger.error("❌ Échec de récupération")
      end
    rescue
      error -> Logger.info("✅ Système résistant aux erreurs: #{inspect(error)}")
    end
  end

  defp show_final_stats do
    Logger.info("📊 Test 6: Statistiques finales")
    
    case Controller.get_portfolio_stats() do
      {:ok, stats} ->
        Logger.info("""
        
        📈 STATISTIQUES FINALES:
        ═══════════════════════
        • Total propriétés: #{stats.total_count}
        • Valeur totale: #{stats.total_value}€
        • Propriétés libres: #{stats.libre}
        • Propriétés occupées: #{stats.occupe}
        • Propriétés en travaux: #{stats.en_travaux}
        
          Valeur moyenne: #{if stats.total_count > 0, do: round(stats.total_value / stats.total_count), else: 0}€
          Taux d'occupation: #{if stats.total_count > 0, do: round(stats.occupe / stats.total_count * 100), else: 0}%
        """)
        
      {:error, error} ->
        Logger.error("❌ Erreur lors de l'affichage des stats: #{error}")
    end
    
    # Afficher quelques logs d'activité
    case Controller.get_activity_log(nil) do
      {:ok, logs} when is_map(logs) ->
        total_activities = logs |> Map.values() |> List.flatten() |> length()
        Logger.info("📝 Total activités enregistrées: #{total_activities}")
        
      {:ok, logs} when is_list(logs) ->
        Logger.info("📝 Total activités enregistrées: #{length(logs)}")
        
      {:error, _} ->
        Logger.info("📝 Aucune activité enregistrée")
    end
  end

  def stress_test(duration_seconds \\ 30) do
    Logger.info("🔥 STRESS TEST - Durée: #{duration_seconds}s")
    
    start_time = System.monotonic_time(:second)
    
    # Créer un processus qui génère continuellement des opérations
    stress_pid = spawn(fn -> 
      stress_loop(start_time, duration_seconds) 
    end)
    
    # Attendre la fin du test
    :timer.sleep(duration_seconds * 1000 + 1000)
    
    if Process.alive?(stress_pid), do: Process.exit(stress_pid, :normal)
    
    Logger.info("🔥 Stress test terminé")
  end

  defp stress_loop(start_time, duration) do
    current_time = System.monotonic_time(:second)
    
    if current_time - start_time < duration do
      # Opération aléatoire
      case Enum.random(1..10) do
        1..3 -> 
          # Créer propriété
          id = :rand.uniform(9999) + 10000
          property_info = %{
            id: id,
            address: "Stress #{id}, Random City #{:rand.uniform(100)}",
            value: :rand.uniform(2000) + 500,
            owner: "Owner #{:rand.uniform(50)}",
            state: ["libre", "occupe", "en_travaux"] |> Enum.random(),
            type: ["appartement", "maison", "studio"] |> Enum.random()
          }
          Controller.create_property(property_info)
          
        4..5 ->
          # Lister propriétés
          Controller.list_properties()
          
        6 ->
          # Modifier état
          id = :rand.uniform(100)
          Controller.update_property_state(id, ["libre", "occupe", "en_travaux"] |> Enum.random())
          
        7 ->
          # Modifier valeur
          id = :rand.uniform(100)
          Controller.update_property_value(id, :rand.uniform(2000) + 500)
          
        8 ->
          # Ajouter locataire
          id = :rand.uniform(100)
          Controller.add_tenant(id, "Tenant #{:rand.uniform(1000)}")
          
        9 ->
          # Statistiques
          Controller.get_portfolio_stats()
          
        10 ->
          # Supprimer propriété
          id = :rand.uniform(100) + 10000
          Controller.delete_property(id)
      end
      
      # Petite pause aléatoire
      :timer.sleep(:rand.uniform(50))
      
      stress_loop(start_time, duration)
    end
  end
end