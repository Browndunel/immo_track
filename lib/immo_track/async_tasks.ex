defmodule ImmoTrack.AsyncTasks do
  require Logger

  def send_monthly_report do
    Task.start(fn ->
      Logger.info(" Generating monthly report...")
      :timer.sleep(3000)  # Simuler traitement long
      
      stats = ImmoTrack.Agents.PortfolioTracker.get_stats()
      
      report = """
      
        RAPPORT MENSUEL IMMOTRACK
      ═══════════════════════════════
      Total biens: #{stats.total_count}
      Valeur totale: #{stats.total_value}€
      
      Répartition par état:
      • Libres: #{stats.libre}
      • Occupés: #{stats.occupe}  
      • En travaux: #{stats.en_travaux}
      
      Généré le: #{DateTime.utc_now() |> DateTime.to_string()}
      """
      
      Logger.info(report)
      ImmoTrack.LoggerServer.log(:info, "Monthly report generated")
    end)
  end

  def backup_data do
    Task.start(fn ->
      Logger.info(" Starting data backup...")
      :timer.sleep(2000)
      
      portfolio = ImmoTrack.Agents.PortfolioTracker.list_all()
      activities = ImmoTrack.Agents.ActivityLog.get_all_logs()
      
       _backup_data = %{
        timestamp: DateTime.utc_now(),
        portfolio: portfolio,
        activities: activities,
        stats: ImmoTrack.Agents.PortfolioTracker.get_stats()
      }
      
      # En production, on sauvegarderait en base ou fichier
      Logger.info(" Backup completed - #{map_size(portfolio)} properties saved")
      ImmoTrack.LoggerServer.log(:info, "Data backup completed")
    end)
  end

  def send_notifications do
    Task.start(fn ->
      Logger.info(" Sending notifications...")
      
      portfolio = ImmoTrack.Agents.PortfolioTracker.list_all()
      
      # Notifications pour biens libres depuis longtemps
      libre_properties = portfolio
      |> Enum.filter(fn {_id, prop} -> prop[:state] == "libre" end)
      
      if length(libre_properties) > 0 do
        :timer.sleep(1000)
        Logger.info(" Sent availability notifications for #{length(libre_properties)} properties")
      end
      
      # Notifications pour biens en travaux
      en_travaux = portfolio
      |> Enum.filter(fn {_id, prop} -> prop[:state] == "en_travaux" end)
      
      if length(en_travaux) > 0 do
        :timer.sleep(1000)
        Logger.info("🔧 Sent work progress notifications for #{length(en_travaux)} properties")
      end
      
      ImmoTrack.LoggerServer.log(:info, "Notification batch sent")
    end)
  end

  def analyze_market_trends do
    Task.start(fn ->
      Logger.info(" Analyzing market trends...")
      :timer.sleep(4000)  # Simuler analyse complexe
      
      portfolio = ImmoTrack.Agents.PortfolioTracker.list_all()
      properties = Map.values(portfolio)
      
      if length(properties) > 0 do
        avg_value = properties
        |> Enum.map(& &1[:value] || 0)
        |> Enum.sum()
        |> div(length(properties))
        
        trend_analysis = %{
          average_value: avg_value,
          total_properties: length(properties),
          market_trend: (if avg_value > 1200, do: "hausse", else: "stable"),
          recommendation: (if avg_value > 1500, do: "vendre", else: "conserver")
        }
        
        Logger.info(" Market Analysis Complete: #{inspect(trend_analysis)}")
      end
      
      ImmoTrack.LoggerServer.log(:info, "Market trend analysis completed")
    end)
  end

  def schedule_maintenance_checks do
    # Lancer 3 tâches de maintenance en parallèle
    tasks = [
      Task.async(fn -> check_property_conditions() end),
      Task.async(fn -> verify_tenant_payments() end),
      Task.async(fn -> update_insurance_status() end)
    ]
    
    # Attendre que toutes les tâches se terminent
    results = Task.await_many(tasks, 10_000)
    Logger.info(" All maintenance checks completed: #{inspect(results)}")
  end

  defp check_property_conditions do
    :timer.sleep(2000)
    Logger.info(" Property conditions checked")
    "conditions_ok"
  end

  defp verify_tenant_payments do
    :timer.sleep(1500)
    Logger.info(" Tenant payments verified")  
    "payments_ok"
  end

  defp update_insurance_status do
    :timer.sleep(2500)
    Logger.info(" Insurance status updated")
    "insurance_ok"
  end
end