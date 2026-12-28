defmodule GymStudioWeb.WhatsAppTest do
  use ExUnit.Case, async: true

  alias GymStudioWeb.WhatsApp

  doctest GymStudioWeb.WhatsApp

  test "url/1 uses the default message" do
    assert WhatsApp.url("96170379764") ==
             "https://wa.me/96170379764?text=Hello%2C%20can%20you%20tell%20me%20more%20about%20the%20service%20you%20provide%20at%20React%3F"
  end

  test "url/2 encodes the message" do
    assert WhatsApp.url("96171633970", WhatsApp.plan_message("Standard")) ==
             "https://wa.me/96171633970?text=Hi%2C%20I%20am%20interested%20in%20the%20Standard%20plan."
  end

  test "booking message says what the visitor wants" do
    assert WhatsApp.booking_message() == "Hi, I want to book my free first session."
  end
end
