defmodule Firmware.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        # Children for all targets
        # Starts a worker by calling: Firmware.Worker.start_link(arg)
        # {Firmware.Worker, arg},
      ] ++ target_children()

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Firmware.Supervisor]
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
      [
        # Children for all targets except host
        # Starts a worker by calling: Target.Worker.start_link(arg)
        # {Target.Worker, arg},
        {NervesSSH,
         NervesSSH.Options.with_defaults(
           Application.get_all_env(:nerves_ssh)
           |> Keyword.merge(
             name: :shell,
             port: 2222,
             shell: :disabled,
             daemon_option_overrides: [
               ssh_cli: {NervesSystemShell, []}
             ]
           )
         )},
        NervesContainers.Compose,
        Firmware.Database,
        {Ecto.Migrator, repos: Application.fetch_env!(:ui, :ecto_repos), log_migrator_sql: true}
      ]
    end
  end
end
