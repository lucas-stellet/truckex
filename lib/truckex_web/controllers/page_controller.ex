defmodule TruckexWeb.PageController do
  use TruckexWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
