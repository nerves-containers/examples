defmodule Firmware.Database do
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
    case NervesContainers.Compose.run(
           ["up", "-d", "--wait"],
           Application.app_dir(:firmware, "priv/db")
         ) do
      {_, 0} ->
        :ignore

      {result, code} ->
        Logger.error(
          "Failed to start compose project! Process exited with code: #{code}\n\n#{inspect(result)}"
        )

        {:error, result}
    end
  end
end
