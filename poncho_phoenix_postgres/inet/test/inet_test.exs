defmodule InetTest do
  use ExUnit.Case
  doctest Inet

  test "greets the world" do
    assert Inet.hello() == :world
  end
end
