defmodule GymStudioWeb.WhatsApp do
  @moduledoc """
  WhatsApp links and the messages they open with (#156).

  Every button that opens the branch picker says what the visitor wants, so
  whoever answers knows before the first reply: a booking button sends
  `booking_message/0`, a plan button sends `plan_message/1`. Buttons that
  only mean "contact us" keep `default_message/0`.

  The message carries no branch name: each branch has its own number on its
  own phone, and the visitor picks the branch before WhatsApp opens.

  A button states its message with `data-wa-message`; `assets/js/whatsapp_message.js`
  puts it on the picker's links when the button is tapped.
  """

  @default_message "Hello, can you tell me more about the service you provide at React?"
  @booking_message "Hi, I want to book my free first session."

  @doc "Message for buttons that only mean \"contact us\"."
  def default_message, do: @default_message

  @doc "Message for the booking buttons."
  def booking_message, do: @booking_message

  @doc "Message for a plan's button, e.g. `plan_message(\"Starter\")`."
  def plan_message(plan), do: "Hi, I am interested in the #{plan} plan."

  @doc """
  Click-to-chat link for `number` (digits only, with country code).

      iex> GymStudioWeb.WhatsApp.url("96170379764", "Hi there")
      "https://wa.me/96170379764?text=Hi%20there"
  """
  def url(number, message \\ @default_message) do
    "https://wa.me/#{number}?text=#{URI.encode(message, &URI.char_unreserved?/1)}"
  end
end
