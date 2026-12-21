defmodule GymStudioWeb.DisplayLive do
  @moduledoc """
  In-studio tablet display at `/display` (Horsh Tabet bar, portrait).

  Hidden page: not linked anywhere, `noindex`, and not in the sitemap.

  ## Editing slides

  Slides are the `@slides` list below, shown top to bottom on a loop.

    * `type` picks the layout: `:menu`, `:hours`, `:message` or `:qr`
    * `theme` picks the colors: `:paper`, `:red` or `:ink`
    * `seconds` is how long the slide stays up (default 10)
    * `show_until` (optional) hides the slide after that date, Beirut time

  Menu prices live in `GymStudioWeb.BarMenu`.

  The tablet picks up changes on the next deploy without anyone touching it:
  LiveView reconnects and re-renders, or reloads the page when assets changed.
  """
  use GymStudioWeb, :live_view

  alias GymStudioWeb.BarMenu

  @time_zone "Asia/Beirut"
  @default_seconds 10

  # Re-check `show_until` dates every 15 minutes, so an expired slide drops off
  # a tablet that has been running for days.
  @refresh_ms :timer.minutes(15)

  @slides [
    %{id: "menu", type: :menu, theme: :paper, seconds: 15},
    %{
      id: "holiday-hours",
      type: :hours,
      theme: :red,
      title: ["Holiday", "hours"],
      groups: [
        %{label: "Closed", dates: ["Dec 25", "Jan 1"]},
        %{label: "Open until 2 PM", dates: ["Dec 24", "Dec 31"]}
      ],
      show_until: ~D[2027-01-01]
    },
    %{
      id: "collab",
      type: :message,
      theme: :ink,
      title: ["Something cool is cooking"],
      body: "We're putting together something special for our members. Stay tuned."
    },
    %{
      id: "review",
      type: :qr,
      theme: :red,
      title: ["Enjoying", "your sessions?"],
      qr: "/images/display/review-qr-horsh-tabet.svg",
      qr_alt: "QR code for our Google reviews page",
      caption: ["Scan to leave us a", "Google review"]
    }
  ]

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: schedule_refresh()

    {:ok,
     socket
     |> assign(:page_title, "React Gym")
     |> assign(:clock, clock())
     |> assign_slides()}
  end

  @impl true
  def handle_info(:refresh, socket) do
    schedule_refresh()
    {:noreply, assign_slides(socket)}
  end

  defp schedule_refresh, do: Process.send_after(self(), :refresh, @refresh_ms)

  defp assign_slides(socket), do: assign(socket, :slides, visible_slides(@slides, today()))

  @doc "All configured slides, before date filtering."
  def slides, do: @slides

  @doc "Slides that should show on `date` (a slide's `show_until` day is included)."
  def visible_slides(slides, %Date{} = date) do
    Enum.filter(slides, fn
      %{show_until: %Date{} = last_day} -> Date.compare(date, last_day) != :gt
      _ -> true
    end)
  end

  defp today, do: @time_zone |> DateTime.now!() |> DateTime.to_date()

  defp clock, do: @time_zone |> DateTime.now!() |> Calendar.strftime("%-I:%M %p")

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign(:count, length(assigns.slides))
      |> assign(:slide_ids, Enum.map_join(assigns.slides, ",", & &1.id))

    ~H"""
    <main id="display" class="stage" phx-hook="DisplayRotator" data-slides={@slide_ids}>
      <section
        :for={{slide, index} <- Enum.with_index(@slides)}
        id={"slide-#{slide.id}"}
        class={["slide", "theme-#{slide.theme}"]}
        data-slide
        data-seconds={Map.get(slide, :seconds, default_seconds())}
        data-active={index == 0}
      >
        <header class="top">
          <img src={logo(slide.theme)} alt="React" />
          <span class="clock" data-clock>{@clock}</span>
        </header>
        <.slide slide={slide} />
        <div class="progress" aria-hidden="true">
          <i :for={dot <- 0..(@count - 1)//1} class={dot == index && "on"}></i>
        </div>
      </section>
    </main>
    """
  end

  defp default_seconds, do: @default_seconds

  defp logo(:paper), do: ~p"/images/logo/react-wordmark-black.svg"
  defp logo(_theme), do: ~p"/images/logo/react-wordmark-white.svg"

  @doc "Renders the body of one slide."
  attr :slide, :map, required: true

  def slide(%{slide: %{type: :menu}} = assigns) do
    assigns =
      assigns
      |> assign(:items, BarMenu.items())
      |> assign(:coming_soon, BarMenu.coming_soon())

    ~H"""
    <h1 class="display-type menu-title">Bar</h1>
    <div :for={item <- @items} class={["menu-row", item[:highlight] && "highlight"]}>
      <span class="display-type menu-name">
        {item.name}<span :if={item[:note]} class="menu-note">{item.note}</span>
      </span>
      <span class="menu-price">{item.price}</span>
    </div>
    <p class="menu-soon">{@coming_soon.text} {@coming_soon.emoji}</p>
    """
  end

  def slide(%{slide: %{type: :hours}} = assigns) do
    ~H"""
    <h2 class="display-type hours-title"><.lines lines={@slide.title} /></h2>
    <div :for={group <- @slide.groups} class="hours-group">
      <div class="hours-label">{group.label}</div>
      <div class="display-type hours-dates"><.lines lines={group.dates} /></div>
    </div>
    """
  end

  def slide(%{slide: %{type: :message}} = assigns) do
    ~H"""
    <h2 class="display-type message-title"><.lines lines={@slide.title} /></h2>
    <p class="message-body">{@slide.body}</p>
    """
  end

  def slide(%{slide: %{type: :qr}} = assigns) do
    ~H"""
    <h2 class="display-type qr-title"><.lines lines={@slide.title} /></h2>
    <div class="qr-plate"><img src={@slide.qr} alt={@slide.qr_alt} /></div>
    <p class="qr-caption"><.lines lines={@slide.caption} /></p>
    """
  end

  attr :lines, :list, required: true

  defp lines(assigns) do
    ~H"""
    <%= for {line, i} <- Enum.with_index(@lines) do %>
      <br :if={i > 0} />{line}
    <% end %>
    """
  end
end
