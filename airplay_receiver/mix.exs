defmodule AirplayReceiver.MixProject do
  use Mix.Project

  @app :airplay_receiver
  @version "0.1.0"
  @all_targets [
    :rpi,
    :rpi0,
    :rpi2,
    :rpi3,
    :rpi3_64,
    :rpi4,
    :rpi5,
    :x86_64,
    :x86_64_uefi,
    :bananapi_m1
  ]

  def project do
    [
      app: @app,
      version: @version,
      elixir: "~> 1.18",
      archives: [nerves_bootstrap: "~> 1.13"],
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: [{@app, release()}],
      preferred_cli_target: [run: :host, test: :host],
      aliases: [
        firmware: [
          "nerves_containers.prebuild_compose --platform #{docker_platform()} --output priv/compose.tar",
          "cmd docker buildx build --platform #{docker_platform()} -t app --output type=docker,dest=priv/app.tar priv/shairport",
          "firmware"
        ]
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :runtime_tools],
      mod: {AirplayReceiver.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      # Dependencies for all targets
      {:nerves, "~> 1.10", runtime: false},
      {:shoehorn, "~> 0.9.1"},
      {:ring_logger, "~> 0.11.0"},
      {:toolshed, "~> 0.4.0"},

      # Allow Nerves.Runtime on host to support development, testing and CI.
      # See config/host.exs for usage.
      {:nerves_runtime, "~> 0.13.0"},

      # Dependencies for all targets except :host
      {:nerves_pack, "~> 0.7.1", targets: @all_targets},
      # {:nerves_ssh_system_shell,
      # github: "nerves-containers/nerves_ssh_system_shell", targets: @all_targets},
      {:nerves_containers,
       github: "nerves-containers/nerves_containers", branch: "development", targets: @all_targets},

      # Dependencies for specific targets
      # NOTE: It's generally low risk and recommended to follow minor version
      # bumps to Nerves systems. Since these include Linux kernel and Erlang
      # version updates, please review their release notes in case
      # changes to your application are needed.
      {:nerves_containers_rpi,
       github: "nerves-containers/nerves_containers_rpi",
       tag: "v1.31.4",
       runtime: false,
       targets: :rpi},
      {:nerves_containers_rpi3,
       github: "nerves-containers/nerves_containers_rpi3",
       tag: "v1.31.4",
       runtime: false,
       targets: :rpi3},
      {:nerves_containers_rpi3_64,
       github: "nerves-containers/nerves_containers_rpi3_64",
       tag: "v1.31.4",
       runtime: false,
       targets: :rpi3_64},
      {:nerves_containers_rpi4,
       github: "nerves-containers/nerves_containers_rpi4",
       tag: "v1.31.4",
       runtime: false,
       targets: :rpi4},
      {:nerves_containers_rpi5,
       github: "nerves-containers/nerves_containers_rpi5",
       tag: "v0.6.4",
       runtime: false,
       targets: :rpi5},
      {:nerves_containers_x86_64,
       github: "nerves-containers/nerves_containers_x86_64",
       tag: "v1.31.4",
       runtime: false,
       targets: :x86_64},
      {:nerves_containers_x86_64_uefi,
       github: "nerves-containers/nerves_containers_x86_64",
       tag: "v1.31.3",
       runtime: false,
       targets: :x86_64_uefi},
      {:nerves_containers_bananapi_m1,
       github: "nerves-containers/nerves_containers_bananapi_m1",
       tag: "v1.31.4",
       runtime: false,
       targets: :bananapi_m1}
    ]
  end

  def release do
    [
      overwrite: true,
      # Erlang distribution is not started automatically.
      # See https://hexdocs.pm/nerves_pack/readme.html#erlang-distribution
      cookie: "#{@app}_cookie",
      include_erts: &Nerves.Release.erts/0,
      steps: [&Nerves.Release.init/1, :assemble],
      strip_beams: Mix.env() == :prod or [keep: ["Docs"]]
    ]
  end

  # TODO: make this part of nerves_containers or individual systems
  defp docker_platform do
    case Mix.target() do
      :rpi -> "linux/arm/v6"
      :rpi3 -> "linux/arm/v7"
      :rpi3_64 -> "linux/arm64"
      :rpi4 -> "linux/arm64"
      :rpi5 -> "linux/arm64"
      :x86_64 -> "linux/amd64"
      :x86_64_uefi -> "linux/amd64"
      :bananapi_m1 -> "linux/arm/v7"
      _ -> "invalid"
    end
  end
end
