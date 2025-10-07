defmodule AirplayReceiver.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application
  require Logger

  @impl true
  def start(_type, _args) do
    children =
      [
        # Children for all targets
        # Starts a worker by calling: AirplayReceiver.Worker.start_link(arg)
        # {AirplayReceiver.Worker, arg},
      ] ++ target_children()

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AirplayReceiver.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # List all child processes to be supervised
  if Mix.target() == :host do
    defp target_children() do
      [
        # Children that only run on the host during development or test.
        # In general, prefer using `config/host.exs` for differences.
        #
        # Starts a worker by calling: Host.Worker.start_link(arg)
        # {Host.Worker, arg},
      ]
    end
  else
    defp target_children() do
      NervesContainers.Docker.run([
        "load",
        "--input",
        Application.app_dir(:airplay_receiver, "priv/compose.tar")
      ])

      NervesContainers.Docker.run([
        "load",
        "--input",
        Application.app_dir(:airplay_receiver, "priv/app.tar")
      ])

      [
        # Children for all targets except host
        # Starts a worker by calling: Target.Worker.start_link(arg)
        # {Target.Worker, arg},
        # {NervesSSHSystemShell, port: 2222},
        {Task,
         fn ->
           card = find_soundcard()

           NervesContainers.Compose.run(
             ["up", "-d"],
             Application.app_dir(:airplay_receiver, "priv/shairport"),
             env: %{"AIRPLAY_AUDIO_DEVICE" => card}
           )
         end}
      ]
    end
  end

  defp find_soundcard do
    if card = Application.get_env(:airplay_receiver, :card) do
      card
    else
      cards =
        File.ls!("/proc/asound")
        |> Enum.filter(&(File.lstat!(Path.join("/proc/asound", &1)).type == :symlink))

      case cards do
        [] ->
          Logger.error("Did not find any soundcards in /proc/asound!")
          nil

        [card | _] = cards ->
          Logger.info("Found soundcards: #{inspect(cards)}, selecting first: #{card}")
          card
      end
    end
  end
end
