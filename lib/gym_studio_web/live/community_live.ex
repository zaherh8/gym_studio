defmodule GymStudioWeb.CommunityLive do
  @moduledoc """
  Community page at /community (#148): group classes and studio events.

  Ships disabled. With `:community_enabled` off, the route returns 404 and the
  footer link is not rendered, so the page is invisible until it is switched
  on. Switching it on is a one-line change in `config/config.exs`.
  """
  use GymStudioWeb, :live_view

  defmodule NotEnabledError do
    @moduledoc "Raised while the community page is switched off; renders as 404."
    defexception message: "community page is not enabled", plug_status: 404
  end

  # Adding photos means adding entries here, not markup. Each photo is
  # uploaded to the CDN as `<base>-400w.jpg` and `<base>-800w.jpg`, the same
  # convention as the trainer photos:
  #
  #     photos: [photo("community/yoga-1", "Morning yoga at Jal El Dib")]
  #
  # Albums with no photos are not rendered, so an album can be listed here
  # before its photos exist.
  @albums [
    %{category: "Classes", title: "Stretching", photos: []},
    %{category: "Classes", title: "Yoga", photos: []},
    %{category: "Events", title: "Christmas Gathering", photos: []},
    %{category: "Events", title: "Halloween", photos: []}
  ]

  @categories ["Classes", "Events"]

  @doc "Whether the community page is switched on."
  def enabled?, do: Application.get_env(:gym_studio, :community_enabled, false)

  @doc "Builds a photo entry from a CDN base path, with responsive variants."
  def photo(base, alt) do
    %{
      src: GymStudioWeb.CDN.url("/images/#{base}-800w.jpg"),
      srcset:
        "#{GymStudioWeb.CDN.url("/images/#{base}-400w.jpg")} 400w, " <>
          "#{GymStudioWeb.CDN.url("/images/#{base}-800w.jpg")} 800w",
      alt: alt
    }
  end

  @impl true
  def mount(_params, _session, socket) do
    unless enabled?(), do: raise(NotEnabledError)

    {:ok,
     socket
     |> assign(:page_title, "Community")
     |> assign(:sections, sections(albums()))}
  end

  # Indirection so QA can render the page with stand-in photos without
  # touching the committed data.
  defp albums, do: Application.get_env(:gym_studio, :community_albums, @albums)

  # Groups albums under their category, dropping albums without photos and
  # categories left empty as a result.
  defp sections(albums) do
    for category <- @categories,
        with_photos = Enum.filter(albums, &(&1.category == category and &1.photos != [])),
        with_photos != [],
        do: {category, with_photos}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-base-100">
      <section class="py-16 sm:py-20 bg-base-200">
        <div class="container mx-auto px-4 text-center">
          <span class="inline-block text-primary font-semibold text-sm uppercase tracking-wider mb-3">
            Community
          </span>
          <h1 class="text-4xl md:text-5xl font-bold mb-4">
            Life at <span class="text-primary">React</span>
          </h1>
          <p class="text-lg text-base-content/70 max-w-2xl mx-auto">
            Group classes, studio events, and the people who make them.
          </p>
        </div>
      </section>

      <div class="container mx-auto px-4 py-12 sm:py-16 space-y-14">
        <p :if={@sections == []} data-community-empty class="text-center text-base-content/60 py-12">
          Photos coming soon.
        </p>

        <section :for={{category, albums} <- @sections} data-community-category={category}>
          <h2 class="text-2xl sm:text-3xl font-bold mb-8">{category}</h2>

          <div class="space-y-10">
            <div :for={album <- albums} data-community-album={album.title}>
              <h3 class="text-lg font-semibold mb-4">{album.title}</h3>
              <div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-3 sm:gap-4">
                <img
                  :for={photo <- album.photos}
                  src={photo.src}
                  srcset={photo[:srcset]}
                  sizes="(max-width: 640px) 50vw, (max-width: 1024px) 33vw, 25vw"
                  alt={photo.alt}
                  loading="lazy"
                  decoding="async"
                  class="w-full aspect-square object-cover rounded-xl bg-base-300"
                />
              </div>
            </div>
          </div>
        </section>
      </div>
    </div>
    """
  end
end
