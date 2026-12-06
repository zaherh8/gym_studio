defmodule GymStudioWeb.MenuLive do
  @moduledoc """
  Bar menu at /menu, reached by scanning the QR code at the bar (#147).

  Standalone layout with no nav or footer: the visitor is already in the
  studio and wants a price, nothing else.
  """
  use GymStudioWeb, :live_view

  # Prices change, so they live here and nowhere else. Updating one is a
  # one-line change.
  @items [
    %{name: "Gatorade", price: "300 000 LBP"},
    %{name: "Small Gatorade", price: "200 000 LBP"},
    %{name: "Coffee", price: "200 000 LBP"},
    %{name: "Water", price: "Free 😃", note: "Stay Hydrated!", highlight: true}
  ]

  # Kept apart from the text so the emoji can sit on a light chip: Apple draws
  # 🔜 as a dark grey arrow, which all but disappears on this background.
  @coming_soon %{text: "Stay tuned for our protein snacks", emoji: "🔜"}

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Bar Menu")
     |> assign(:items, @items)
     |> assign(:coming_soon, @coming_soon)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="min-h-screen w-full bg-gradient-to-b from-neutral to-base-300 flex flex-col items-center px-5 pt-12 pb-safe-bottom">
      <a href={~p"/"} aria-label="React Gym home" class="mb-3">
        <img src={~p"/images/logo/react-wordmark-white.svg"} alt="React" class="h-12 w-auto" />
      </a>

      <h1 class="text-white text-3xl font-black tracking-tight mb-1">Bar Menu</h1>
      <p class="text-white/60 text-sm mb-8">Refuel before or after your session</p>

      <ul class="w-full max-w-sm space-y-3" aria-label="Menu items">
        <li
          :for={item <- @items}
          data-menu-item
          class={[
            "flex items-center justify-between gap-4 px-5 py-4 rounded-2xl border",
            if(item[:highlight],
              do: "bg-primary/15 border-primary/40",
              else: "bg-white/5 border-white/10"
            )
          ]}
        >
          <div class="min-w-0">
            <p class="text-white text-lg font-semibold">{item.name}</p>
            <p :if={item[:note]} class="text-white/70 text-sm">{item.note}</p>
          </div>
          <%!-- nowrap so "300 000 LBP" never breaks across lines on a narrow phone --%>
          <p class={[
            "shrink-0 whitespace-nowrap font-bold tabular-nums",
            if(item[:highlight], do: "text-primary text-xl", else: "text-white text-lg")
          ]}>
            {item.price}
          </p>
        </li>
      </ul>

      <p
        data-menu-coming-soon
        class="w-full max-w-sm mt-6 px-5 py-4 rounded-2xl border border-dashed border-white/20 text-center text-white/80 text-sm"
      >
        {@coming_soon.text}
        <span class="inline-flex items-center justify-center ml-1 px-1.5 rounded-md bg-white/90 align-middle">
          {@coming_soon.emoji}
        </span>
      </p>
    </main>
    """
  end
end
