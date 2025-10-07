defmodule Inet.Wait do
  @moduledoc """
  Delays app start until Hetzner cloud networking has been fixed.
  """

  require Logger

  def child_spec(_) do
    %{
      id: __MODULE__,
      start: {__MODULE__, :start_link, []},
      type: :worker,
      restart: :transient,
      shutdown: 500
    }
  end

  @doc false
  def start_link do
      if VintageNet.get(["connection"]) == :lan do
        System.shell("/inet.sh")
        :ignore
      else
        Logger.info("Wait for lan...")
        wait_for_internet(1)
      end
  end

  defp wait_for_internet(n) do
    Process.sleep(5000)

    if VintageNet.get(["connection"]) == :lan do
      System.shell("/inet.sh")
      :ignore
    else
      Logger.info("Still waiting for internet connection. Try #{n + 1}...")

      wait_for_internet(n + 1)
    end
  end
end
