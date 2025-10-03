defmodule TruckexWeb.ErrorJSONTest do
  use TruckexWeb.ConnCase, async: true

  test "renders 404" do
    assert TruckexWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert TruckexWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
