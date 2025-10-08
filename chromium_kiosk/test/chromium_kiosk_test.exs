defmodule ChromiumKioskTest do
  use ExUnit.Case
  doctest ChromiumKiosk

  test "greets the world" do
    assert ChromiumKiosk.hello() == :world
  end
end
