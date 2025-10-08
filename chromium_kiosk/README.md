# ChromiumKiosk

A very bad Chromium + Xorg based kiosk system.

This is based on 5+ year old code and should be rebuilt completely.
The docker image is way too big to be included in the root fs, so it is downloaded on first boot and loaded into docker (this can take quite a while on a slow SD card!).

TODO: more docs, create more minimal system

The displayed URL can be configured by setting

```elixir
config :chromium_kiosk, :url, "https://example.com"
```

in your `config/target.exs`.

## Targets

This was tested on Raspberry Pi 4 and x86 (AMD GPU).

## Getting Started

To start your Nerves app:
  * `export MIX_TARGET=my_target` or prefix every command with
    `MIX_TARGET=my_target`. For example, `MIX_TARGET=rpi3`
  * Install dependencies with `mix deps.get`
  * Create firmware with `mix firmware`
  * Burn to an SD card with `mix burn`
