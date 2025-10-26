defmodule ImmoTrack.Properties.Property do
  use Ecto.Schema
  import Ecto.Changeset

  schema "properties" do
    field :value, :integer
    field :state, :string
    field :address, :string
    field :owner_id, :id
    field :tenant_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(property, attrs) do
    property
    |> cast(attrs, [:address, :state, :value])
    |> validate_required([:address, :state, :value])
    |> unique_constraint(:address)
  end
end
