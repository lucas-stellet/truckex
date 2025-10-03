defmodule TruckexWeb.TravelController.Input do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false
  embedded_schema do
    field :vehicle_id, :string
    field :driver_id, :string
    field :latitude, :float
    field :longitude, :float
    field :speed, :float
    field :timestamp, :string
  end

  @required_fields [:vehicle_id, :driver_id, :latitude, :longitude]
  @optional_fields [:speed, :timestamp]

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, @required_fields ++ @optional_fields)
    |> validate_required(@required_fields)
    |> validate_number(:latitude, greater_than_or_equal_to: -90, less_than_or_equal_to: 90)
    |> validate_number(:longitude, greater_than_or_equal_to: -180, less_than_or_equal_to: 180)
    |> validate_number(:speed, greater_than_or_equal_to: 0)
  end

  def validate(attrs) do
    changeset = changeset(attrs)

    case apply_action(changeset, :validate) do
      {:ok, data} -> {:ok, data}
      {:error, changeset} -> {:error, format_errors(changeset)}
    end
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
