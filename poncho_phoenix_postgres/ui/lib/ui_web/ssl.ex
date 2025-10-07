defmodule Ui.Plug.SSL do
  @moduledoc """
  SSL redirect excluding the health endpoints

  https://github.com/elixir-plug/plug/issues/815
  """

  defdelegate init(opts), to: Plug.SSL

  def call(%{request_path: "/healthz"} = conn, _opts), do: conn
  def call(%{request_path: "/api/sys/" <> _} = conn, _opts), do: conn
  def call(%{request_path: "/.well-known/" <> _} = conn, _opts), do: conn

  def call(conn, opts) do
    Plug.SSL.call(conn, opts)
  end
end
