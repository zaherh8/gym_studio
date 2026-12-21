defmodule GymStudioWeb.MenuLive do
  @moduledoc """
  Bar menu at /menu, reached by scanning the QR code at the bar (#147).

  Standalone layout with no nav or footer: the visitor is already in the
  studio and wants a price, nothing else. Same poster style as the menu slide
  on the in-studio tablet; styles live in the `menu` layout.

  Items and prices come from `GymStudioWeb.BarMenu`.
  """
  use GymStudioWeb, :live_view

  alias GymStudioWeb.BarMenu

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Bar Menu")
     |> assign(:items, BarMenu.items())
     |> assign(:coming_soon, BarMenu.coming_soon())}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="menu">
      <a href={~p"/"} aria-label="React Gym home" class="menu-logo">
        <img src={~p"/images/logo/react-wordmark-black.svg"} alt="React" />
      </a>

      <h1 class="display-type menu-title">Bar</h1>

      <ul aria-label="Menu items">
        <li
          :for={item <- @items}
          data-menu-item
          class={["menu-row", item[:highlight] && "highlight"]}
        >
          <span class="display-type menu-name">
            {item.name}<span :if={item[:note]} class="menu-note">{item.note}</span>
          </span>
          <%!-- nowrap so "300 000 LBP" never breaks across lines on a narrow phone --%>
          <span class="menu-price">{item.price}</span>
        </li>
      </ul>

      <p data-menu-coming-soon class="menu-soon">
        {@coming_soon.text} {@coming_soon.emoji}
      </p>
    </main>
    """
  end
end
