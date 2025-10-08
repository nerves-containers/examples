defmodule ChromiumKiosk.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        # Children for all targets
        # Starts a worker by calling: ChromiumKiosk.Worker.start_link(arg)
        # {ChromiumKiosk.Worker, arg},
      ] ++ target_children()

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ChromiumKiosk.Supervisor]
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
    @target Mix.target()
    defp target_children() do
      Application.ensure_all_started(:req)

      if not File.exists?("/root/kiosk.tar") do
        case Req.get!("https://nerves-containers.steffend.me/examples/kiosk_image_#{@target}.tar",
              into: File.stream!("/root/kiosk.tar")
            ) do
          %Req.Response{status: 200} -> :ok
          res -> raise "Failed to download kiosk image: #{inspect(res)}"
        end
      end

      NervesContainers.Docker.run([
        "load",
        "--input",
        Application.app_dir(:chromium_kiosk, "priv/compose.tar")
      ])

      NervesContainers.Docker.run(["load", "--input", "/root/kiosk.tar"])

      [
        # Children for all targets except host
        # Starts a worker by calling: Target.Worker.start_link(arg)
        # {Target.Worker, arg},
        {NervesSSHSystemShell, port: 2222},
        {Task,
         fn ->
           NervesContainers.Compose.run(
             ["up", "-d"],
             Application.app_dir(:chromium_kiosk, "priv/kiosk"),
             env: %{"URL" => Application.get_env(:chromium_kiosk, :url, "https://nerves-project.org")}
           )
         end}
      ]
    end
  end
end
