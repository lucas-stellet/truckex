defmodule TruckexWeb.Router do
  use TruckexWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TruckexWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", TruckexWeb do
    pipe_through :browser

    live "/", MapLive
  end

  scope "/travel/events", TruckexWeb do
    pipe_through :api

    post "/:travel_id", TravelController, :register
  end

  # Other scopes may use custom stacks.
  # scope "/api", TruckexWeb do
  #   pipe_through :api
  # end

  # Enable Swoosh mailbox preview in development
  if Application.compile_env(:truckex, :dev_routes) do
    scope "/dev" do
      pipe_through :browser

      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
