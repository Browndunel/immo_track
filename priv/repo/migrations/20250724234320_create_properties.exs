defmodule ImmoTrack.Repo.Migrations.CreateProperties do
  use Ecto.Migration

  def change do
    create table(:properties) do
      add :address, :string
      add :state, :string
      add :value, :integer
      add :owner_id, references(:owners, on_delete: :nothing)
      add :tenant_id, references(:tenants, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create unique_index(:properties, [:address])
    create index(:properties, [:owner_id])
    create index(:properties, [:tenant_id])
  end
end
