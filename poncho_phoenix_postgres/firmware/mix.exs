defmodule Firmware.MixProject do
  use Mix.Project

  @app :firmware
  @version "0.1.0"
  @all_targets [
    :rpi,
    :rpi0,
    :rpi2,
    :rpi3,
    :rpi3a,
    :rpi4,
    :rpi5,
    :x86_64,
    :qemu_aarch64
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
      preferred_cli_target: [run: :host, test: :host]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :runtime_tools],
      mod: {Firmware.Application, []}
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

      {:inet, path: "../inet", targets: @all_targets},

      # Dependencies for all targets except :host
      {:nerves_pack, "~> 0.7.1", targets: @all_targets},
      {:nerves_ssh_system_shell,
       github: "nerves-containers/nerves_ssh_system_shell", targets: @all_targets},
      {:nerves_containers,
       github: "nerves-containers/nerves_containers", branch: "development", targets: @all_targets},

      # Poncho dependencies
      # See https://embedded-elixir.com/post/2017-05-19-poncho-projects
      {:ui, path: "../ui", env: Mix.env()},

      # Dependencies for specific targets
      # NOTE: It's generally low risk and recommended to follow minor version
      # bumps to Nerves systems. Since these include Linux kernel and Erlang
      # version updates, please review their release notes in case
      # changes to your application are needed.
      {:nerves_containers_rpi4,
       github: "nerves-containers/nerves_containers_rpi4",
       tag: "v1.31.4",
       targets: :rpi4},
      {:nerves_containers_qemu_aarch64,
       github: "nerves-containers/nerves_containers_qemu_aarch64",
       tag: "v0.2.0",
       targets: :qemu_aarch64},
      {:nerves_containers_x86_64,
       github: "nerves-containers/nerves_containers_x86_64",
       tag: "v1.31.4",
       targets: :x86_64}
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
end
