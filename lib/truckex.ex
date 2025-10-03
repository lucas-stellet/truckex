defmodule Truckex do
  @moduledoc """
  Truckex keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  alias Truckex.UseCase.RegisterTravel

  defdelegate register_travel(params), to: RegisterTravel, as: :execute

  def check_travel_details
end
