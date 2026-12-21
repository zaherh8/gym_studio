defmodule GymStudioWeb.BarMenu do
  @moduledoc """
  Bar menu items and prices, in one place.

  Both the phone menu (`/menu`) and the in-studio tablet (`/display`) read
  from here, so a price only has to be changed once. Items with
  `highlight: true` get the brand-red treatment.
  """

  @items [
    %{name: "Gatorade", price: "300 000 LBP"},
    %{name: "Small Gatorade", price: "200 000 LBP"},
    %{name: "Coffee", price: "200 000 LBP"},
    %{name: "Water", price: "Free 😃", note: "Stay Hydrated!", highlight: true}
  ]

  @coming_soon %{text: "Stay tuned for our protein snacks", emoji: "🔜"}

  @doc "Menu items in display order."
  def items, do: @items

  @doc "The teaser line shown under the menu."
  def coming_soon, do: @coming_soon
end
