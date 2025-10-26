defmodule ImmoTrack.Properties do
  import Ecto.Query, warn: false
  alias ImmoTrack.Repo
  alias ImmoTrack.Properties.Property
  alias ImmoTrack.Owners.Owner
  alias ImmoTrack.Tenants.Tenant

  # CRUD Operations avec gestion d'erreurs
  def create_property(attrs \\ %{}) do
    try do
      %Property{}
      |> Property.changeset(attrs)
      |> Repo.insert()
    rescue
      error ->
        Logger.error("Database error creating property: #{inspect(error)}")
        {:error, "Database error occurred"}
    end
  end

  def get_property!(id), do: Repo.get!(Property, id)

  def get_property(id) do
    try do
      case Repo.get(Property, id) do
        nil -> {:error, :not_found}
        property -> {:ok, property}
      end
    rescue
      error ->
        Logger.error("Database error getting property: #{inspect(error)}")
        {:error, "Database error occurred"}
    end
  end

  def list_properties do
    try do
      Property
      |> preload([:owner, :tenant])
      |> Repo.all()
    rescue
      error ->
        Logger.error("Database error listing properties: #{inspect(error)}")
        []
    end
  end

  def update_property(%Property{} = property, attrs) do
    try do
      property
      |> Property.changeset(attrs)
      |> Repo.update()
    rescue
      error ->
        Logger.error("Database error updating property: #{inspect(error)}")
        {:error, "Database error occurred"}
    end
  end

  def delete_property(%Property{} = property) do
    try do
      Repo.delete(property)
    rescue
      error ->
        Logger.error("Database error deleting property: #{inspect(error)}")
        {:error, "Database error occurred"}
    end
  end

  # Requêtes métier spécifiques
  def get_properties_by_state(state) do
    try do
      from(p in Property, where: p.state == ^state)
      |> preload([:owner, :tenant])
      |> Repo.all()
    rescue
      error ->
        Logger.error("Database error filtering by state: #{inspect(error)}")
        []
    end
  end

  def get_total_rental_value do
    try do
      result = from(p in Property, select: sum(p.value)) |> Repo.one()
      result || 0
    rescue
      error ->
        Logger.error("Database error calculating total value: #{inspect(error)}")
        0
    end
  end

  def get_properties_by_owner(owner_id) do
    try do
      from(p in Property, where: p.owner_id == ^owner_id)
      |> preload([:owner, :tenant])
      |> Repo.all()
    rescue
      error ->
        Logger.error("Database error filtering by owner: #{inspect(error)}")
        []
    end
  end

  def get_available_properties do
    get_properties_by_state("libre")
  end

  def get_occupied_properties do
    get_properties_by_state("occupe")
  end

  def get_properties_under_work do
    get_properties_by_state("en_travaux")
  end

  def get_revenue_by_owner do
    try do
      from(p in Property,
        join: o in Owner, on: p.owner_id == o.id,
        group_by: [o.id, o.name],
        select: {o.name, sum(p.value)})
      |> Repo.all()
      |> Enum.map(fn {name, total} -> %{owner: name, total_value: total || 0} end)
    rescue
      error ->
        Logger.error("Database error calculating revenue by owner: #{inspect(error)}")
        []
    end
  end

  # Suite des fonctions de recherche et requêtes avancées
def search_properties_by_address(address_part) do
  try do
    from(p in Property, 
         where: ilike(p.address, ^"%#{address_part}%"))
    |> preload([:owner, :tenant])
    |> Repo.all()
  rescue
    error ->
      Logger.error("Database error searching properties: #{inspect(error)}")
      []
  end
end

def get_properties_above_value(min_value) do
  try do
    from(p in Property, where: p.value >= ^min_value)
    |> preload([:owner, :tenant])
    |> Repo.all()
  rescue
    error ->
      Logger.error("Database error filtering by value: #{inspect(error)}")
      []
  end
end

def get_property_count_by_state do
  try do
    from(p in Property,
         group_by: p.state,
         select: {p.state, count(p.id)})
    |> Repo.all()
    |> Enum.into(%{})
  rescue
    error ->
      Logger.error("Database error counting by state: #{inspect(error)}")
      %{}
  end
end

def sync_with_memory_cache do
  """
  Synchronise la base avec le cache en mémoire (PortfolioTracker)
  """
  try do
    properties = list_properties()
    
    # Vider le cache
    ImmoTrack.Agents.PortfolioTracker.clear_all()
    
    # Recharger depuis la base
    Enum.each(properties, fn property ->
      property_info = %{
        id: property.id,
        address: property.address,
        value: property.value,
        state: property.state,
        owner: property.owner && property.owner.name,
        tenant: property.tenant && property.tenant.name
      }
      
      ImmoTrack.Agents.PortfolioTracker.update_property(property.id, property_info)
    end)
    
    Logger.info("Memory cache synchronized with database")
    {:ok, length(properties)}
  rescue
    error ->
      Logger.error("Error synchronizing cache: #{inspect(error)}")
      {:error, "Synchronization failed"}
  end
end
end