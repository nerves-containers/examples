defmodule Mix.Tasks.PrebuildKiosk do
  def run(_args) do
    System.shell(
      "docker buildx build --platform #{docker_platform()} -t app --output type=docker,dest=kiosk_image_#{Mix.target()}.tar -f priv/kiosk/#{dockerfile()} priv/kiosk",
      into: IO.binstream(:stdio, :line),
      stderr_to_stdout: true
    )
  end

  defp docker_platform do
    case Mix.target() do
      :rpi4 -> "linux/arm64"
      :rpi5 -> "linux/arm64"
      :x86_64 -> "linux/amd64"
      :x86_64_uefi -> "linux/amd64"
      _ -> "invalid"
    end
  end

  defp dockerfile do
    case Mix.target() do
      :rpi4 -> "Dockerfile.rpi"
      :rpi5 -> "Dockerfile.rpi"
      :x86_64 -> "Dockerfile.amd64"
      :x86_64_uefi -> "Dockerfile.amd64"
      _ -> "invalid"
    end
  end
end
