defmodule ImmoTrack.CLI do
  alias ImmoTrack.Controller
  alias ImmoTrack.Demo
  alias ImmoTrack.AsyncTasks
  alias ImmoTrack.Properties
  require Logger

  def start do
    IO.puts("""
    
    🏠 ════════════════════════════════════════
       Bienvenue sur ImmoTrack votre
       Système de gestion immobilière en Elixir
    ════════════════════════════════════════ 🏠
    """)
    
    main_menu()
  end

  defp main_menu do
    IO.puts("""
    
      MENU PRINCIPAL:
    ─────────────────────
    1  - 🏗️  Créer un bien
    2  - 📋 Lister tous les biens
    3  - 🔍 Voir détails d'un bien
    4  - ⚡ Modifier état d'un bien
    5  - 💰 Modifier valeur d'un bien
    6  - 👤 Ajouter un locataire
    7  - 🚪 Retirer un locataire
    8  - 🗑️  Supprimer un bien
    9  - 📊 Statistiques du portefeuille
    10 - 📝 Journal d'activité
    11 - 🔄 Synchroniser avec la base
    12 - 🎲 Créer des biens de démo
    13 - ⚡ Simuler activité
    14 - 📧 Tâches asynchrones
    15 - 🔍 Recherches avancées
    0  - ❌ Quitter
    """)

    choice = IO.gets("👉 Votre choix: ") |> String.trim()
    handle_choice(choice)
  end

  defp handle_choice("1"), do: create_property_interactive()
  defp handle_choice("2"), do: list_properties()
  defp handle_choice("3"), do: view_property_details()
  defp handle_choice("4"), do: update_property_state()
  defp handle_choice("5"), do: update_property_value()
  defp handle_choice("6"), do: add_tenant()
  defp handle_choice("7"), do: remove_tenant()
  defp handle_choice("8"), do: delete_property()
  defp handle_choice("9"), do: show_statistics()
  defp handle_choice("10"), do: show_activity_log()
  defp handle_choice("11"), do: sync_database()
  defp handle_choice("12"), do: create_demo_properties()
  defp handle_choice("13"), do: simulate_activity()
  defp handle_choice("14"), do: async_tasks_menu()
  defp handle_choice("15"), do: advanced_search_menu()
  defp handle_choice("0"), do: quit()
  defp handle_choice(_), do: invalid_choice()

  defp create_property_interactive do
    IO.puts("\n CRÉATION D'UN NOUVEAU BIEN")
    IO.puts("─────────────────────────────")
    
    id = prompt_integer("ID du bien")
    address = prompt_string("Adresse")
    value = prompt_integer("Valeur locative (€)")
    owner = prompt_string("Nom du propriétaire")
    
    state = prompt_choice("État initial", ["libre", "occupe", "en_travaux"], "libre")
    property_type = prompt_choice("Type de bien", ["appartement", "maison", "studio"], "appartement")

    property_info = %{
      id: id,
      address: address,
      value: value,
      owner: owner,
      state: state,
      type: property_type
    }

    case Controller.create_property(property_info) do
      {:ok, message} -> 
        IO.puts("✅ #{message}")
      {:error, error} -> 
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp list_properties do
    IO.puts("\n LISTE DES BIENS")
    IO.puts("─────────────────")
    
    case Controller.list_properties() do
      {:ok, properties} when map_size(properties) == 0  ->
        IO.puts("Aucun bien enregistré.")
      {:ok, properties} ->
        properties
        |> Enum.each(fn {id, property} ->
          state_emoji = case property[:state] do
            "libre" -> "🟢"
            "occupe" -> "🔴" 
            "en_travaux" -> "🟡"
            _ -> "⚪"
          end
          
          IO.puts("#{state_emoji} Bien ##{id}")
          IO.puts("   📍 #{property[:address]}")
          IO.puts("   💰 #{property[:value]}€")
          IO.puts("   👤 Propriétaire: #{property[:owner]}")
          if property[:tenant], do: IO.puts("   Locataire: #{property[:tenant]}")
          IO.puts("")
        end)
      {:error, error} ->
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp view_property_details do
    IO.puts("\n DÉTAILS D'UN BIEN")
    IO.puts("───────────────────")
    
    id = prompt_integer("ID du bien à consulter")
    
    case Controller.get_property(id) do
      {:ok, property} ->
        IO.puts("""
        
          BIEN ##{property.id}
        ══════════════════════
          Adresse: #{property[:address]}
          Valeur: #{property[:value]}€
          État: #{property[:state]}
          Propriétaire: #{property[:owner]}
          Type: #{property[:type] || "N/A"}
          Locataire: #{property[:tenant] || "Aucun"}
        """)
      {:error, error} ->
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp update_property_state do
    IO.puts("\n MODIFICATION ÉTAT D'UN BIEN")
    IO.puts("─────────────────────────────")
    
    id = prompt_integer("ID du bien")
    new_state = prompt_choice("Nouvel état", ["libre", "occupe", "en_travaux"])
    
    case Controller.update_property_state(id, new_state) do
      {:ok, message} -> IO.puts("✅ #{message}")
      {:error, error} -> IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp update_property_value do
    IO.puts("\n MODIFICATION VALEUR D'UN BIEN")
    IO.puts("────────────────────────────────")
    
    id = prompt_integer("ID du bien")
    new_value = prompt_integer("Nouvelle valeur locative (€)")
    
    case Controller.update_property_value(id, new_value) do
      {:ok, message} -> IO.puts("✅ #{message}")
      {:error, error} -> IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp add_tenant do
    IO.puts("\n AJOUT D'UN LOCATAIRE")
    IO.puts("──────────────────────")
    
    id = prompt_integer("ID du bien")
    tenant_name = prompt_string("Nom du locataire")
    
    case Controller.add_tenant(id, tenant_name) do
      {:ok, message} -> IO.puts("✅ #{message}")
      {:error, error} -> IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp remove_tenant do
    IO.puts("\n RETRAIT D'UN LOCATAIRE")
    IO.puts("────────────────────────")
    
    id = prompt_integer("ID du bien")
    
    case Controller.remove_tenant(id) do
      {:ok, message} -> IO.puts("✅ #{message}")
      {:error, error} -> IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp delete_property do
    IO.puts("\n SUPPRESSION D'UN BIEN")
    IO.puts("────────────────────────")
    
    id = prompt_integer("ID du bien à supprimer")
    
    confirm = IO.gets("⚠️  Êtes-vous sûr ? (oui/non): ") |> String.trim() |> String.downcase()
    
    if confirm in ["oui", "o", "yes", "y"] do
      case Controller.delete_property(id) do
        {:ok, message} -> IO.puts("✅ #{message}")
        {:error, error} -> IO.puts("❌ Erreur: #{error}")
      end
    else
      IO.puts("❌ Suppression annulée")
    end

    continue_or_menu()
  end

  defp show_statistics do
    IO.puts("\n STATISTIQUES DU PORTEFEUILLE")
    IO.puts("══════════════════════════════")
    
    case Controller.get_portfolio_stats() do
      {:ok, stats} ->
        IO.puts("""
        
           RÉSUMÉ:
        ┌─────────────────────────────┐
        │ Total biens: #{String.pad_leading("#{stats.total_count}", 12)} │
        │ Valeur totale: #{String.pad_leading("#{stats.total_value}€", 10)} │
        └─────────────────────────────┘
        
           RÉPARTITION PAR ÉTAT:
        🟢 Libres:     #{stats.libre}
        🔴 Occupés:    #{stats.occupe}
        🟡 En travaux: #{stats.en_travaux}
        """)
      {:error, error} ->
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp show_activity_log do
    IO.puts("\n JOURNAL D'ACTIVITÉ")
    IO.puts("────────────────────")
    
    owner = IO.gets("Propriétaire (laissez vide pour tout voir): ") |> String.trim()
    owner = if owner == "", do: nil, else: owner
    
    case Controller.get_activity_log(owner) do
      {:ok, logs} when is_map(logs) ->
        if map_size(logs) == 0 do
          IO.puts("Aucune activité enregistrée.")
        else
          logs
          |> Enum.each(fn {owner_name, activities} ->
            IO.puts("\n #{owner_name}:")
            activities
            |> Enum.take(10)  # Dernières 10 activités
            |> Enum.each(fn activity ->
              timestamp = DateTime.to_string(activity.timestamp)
              IO.puts("   • #{activity.action} (#{timestamp})")
            end)
          end)
        end
      {:ok, logs} when is_list(logs) ->
        if length(logs) == 0 do
          IO.puts("Aucune activité pour ce propriétaire.")
        else
          logs
          |> Enum.take(10)
          |> Enum.each(fn activity ->
            timestamp = DateTime.to_string(activity.timestamp)
            IO.puts("• #{activity.action} (#{timestamp})")
          end)
        end
      {:error, error} ->
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp sync_database do
    IO.puts("\n SYNCHRONISATION AVEC LA BASE")
    IO.puts("──────────────────────────────")
    
    case Properties.sync_with_memory_cache() do
      {:ok, count} -> 
        IO.puts("✅ #{count} biens synchronisés avec succès")
      {:error, error} -> 
        IO.puts("❌ Erreur: #{error}")
    end

    continue_or_menu()
  end

  defp create_demo_properties do
    IO.puts("\n CRÉATION DE BIENS DE DÉMONSTRATION")
    IO.puts("────────────────────────────────────")
    
    count = prompt_integer("Nombre de biens à créer (défaut: 5)", 5)
    
    Demo.create_sample_properties(count)
    IO.puts("✅ Création terminée ! Consultez les logs pour plus de détails.")

    continue_or_menu()
  end

  defp simulate_activity do
    IO.puts("\n⚡ SIMULATION D'ACTIVITÉ")
    IO.puts("──────────────────────")
    
    Demo.simulate_activity()
    IO.puts("✅ Simulation lancée ! Consultez les logs pour voir l'activité.")

    continue_or_menu()
  end

  defp async_tasks_menu do
    IO.puts("\n TÂCHES ASYNCHRONES")
    IO.puts("───────────────────")
    IO.puts("1 -  Générer rapport mensuel")
    IO.puts("2 -  Sauvegarder les données")
    IO.puts("3 -  Envoyer notifications")
    IO.puts("4 -  Analyser tendances marché")
    IO.puts("5 -  Planifier maintenance")
    IO.puts("0 - Retour au menu principal")
    
    choice = IO.gets("Choix: ") |> String.trim()
    
    case choice do
      "1" -> 
        AsyncTasks.send_monthly_report()
        IO.puts("✅ Rapport mensuel en cours de génération...")
      "2" -> 
        AsyncTasks.backup_data()
        IO.puts("✅ Sauvegarde en cours...")
      "3" -> 
        AsyncTasks.send_notifications()
        IO.puts("✅ Notifications en cours d'envoi...")
      "4" -> 
        AsyncTasks.analyze_market_trends()
        IO.puts("✅ Analyse des tendances lancée...")
      "5" -> 
        AsyncTasks.schedule_maintenance_checks()
        IO.puts("✅ Vérifications de maintenance programmées...")
      "0" -> 
        main_menu()
      _ -> 
        IO.puts("❌ Choix invalide")
        async_tasks_menu()
    end

    continue_or_menu()
  end

  defp advanced_search_menu do
    IO.puts("\n RECHERCHES AVANCÉES")
    IO.puts("─────────────────────")
    IO.puts("1 -  Rechercher par adresse")
    IO.puts("2 -  Biens au-dessus d'une valeur")
    IO.puts("3 -  Biens d'un propriétaire")
    IO.puts("4 -  Comptage par état")
    IO.puts("0 -  Retour au menu principal")
    
    choice = IO.gets("Choix: ") |> String.trim()
    
    case choice do
      "1" -> search_by_address()
      "2" -> search_by_value()
      "3" -> search_by_owner()
      "4" -> count_by_state()
      "0" -> main_menu()
      _ -> 
        IO.puts(" Choix invalide")
        advanced_search_menu()
    end
  end

  defp search_by_address do
    address_part = prompt_string("Partie de l'adresse à rechercher")
    
    properties = Properties.search_properties_by_address(address_part)
    
    if length(properties) == 0 do
      IO.puts("Aucun bien trouvé pour '#{address_part}'")
    else
      IO.puts("\n Résultats de recherche:")
      Enum.each(properties, fn property ->
        IO.puts("• Bien ##{property.id}: #{property.address} (#{property.value}€)")
      end)
    end

    continue_or_menu()
  end

  defp search_by_value do
    min_value = prompt_integer("Valeur minimale (€)")
    
    properties = Properties.get_properties_above_value(min_value)
    
    if length(properties) == 0 do
      IO.puts("Aucun bien trouvé au-dessus de #{min_value}€")
    else
      IO.puts("\n Biens au-dessus de #{min_value}€:")
      Enum.each(properties, fn property ->
        IO.puts("• Bien ##{property.id}: #{property.address} (#{property.value}€)")
      end)
    end

    continue_or_menu()
  end

  defp search_by_owner do
    owner_name = prompt_string("Nom du propriétaire")
    
    properties = ImmoTrack.Agents.PortfolioTracker.get_properties_by_owner(owner_name)
    
    if map_size(properties) == 0 do
      IO.puts("Aucun bien trouvé pour le propriétaire '#{owner_name}'")
    else
      IO.puts("\n Biens de #{owner_name}:")
      Enum.each(properties, fn {id, property} ->
        IO.puts("• Bien ##{id}: #{property[:address]} (#{property[:value]}€)")
      end)
    end

    continue_or_menu()
  end

  defp count_by_state do
    counts = Properties.get_property_count_by_state()
    
    IO.puts("\n COMPTAGE PAR ÉTAT:")
    IO.puts("🟢 Libres:     #{Map.get(counts, "libre", 0)}")
    IO.puts("🔴 Occupés:    #{Map.get(counts, "occupe", 0)}")
    IO.puts("🟡 En travaux: #{Map.get(counts, "en_travaux", 0)}")

    continue_or_menu()
  end

  # Fonctions utilitaires
  defp prompt_string(message, default \\ nil) do
    prompt = if default, do: "#{message} (défaut: #{default})", else: message
    input = IO.gets("#{prompt}: ") |> String.trim()
    if input == "" and default, do: default, else: input
  end

  defp prompt_integer(message, default \\ nil) do
    prompt = if default, do: "#{message} (défaut: #{default})", else: message
    
    case IO.gets("#{prompt}: ") |> String.trim() do
      "" when not is_nil(default) -> default
      input ->
        case Integer.parse(input) do
          {number, ""} -> number
          _ -> 
            IO.puts(" Veuillez entrer un nombre valide")
            prompt_integer(message, default)
        end
    end
  end

  defp prompt_choice(message, choices, default \\ nil) do
    choices_str = Enum.join(choices, "/")
    prompt = if default, do: "#{message} (#{choices_str}, défaut: #{default})", else: "#{message} (#{choices_str})"
    
    case IO.gets("#{prompt}: ") |> String.trim() |> String.downcase() do
      "" when not is_nil(default) -> default
      input ->
        if input in choices do
          input
        else
          IO.puts(" Choix invalide. Options: #{choices_str}")
          prompt_choice(message, choices, default)
        end
    end
  end

  defp continue_or_menu do
    IO.gets("\n⏎ Appuyez sur Entrée pour continuer...")
    main_menu()
  end

  defp invalid_choice do
    IO.puts(" Choix invalide, veuillez réessayer.")
    continue_or_menu()
  end

  defp quit do
    IO.puts("""
    
       Merci d'avoir utilisé ImmoTrack !
    
       Système arrêté proprement.
    """)
    System.halt(0)
  end
end