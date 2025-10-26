defmodule ImmoTrack.Repo do
  use Ecto.Repo,
    otp_app: :immo_track,
    adapter: Ecto.Adapters.Postgres
end
