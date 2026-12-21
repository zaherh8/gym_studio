defmodule GymStudioWeb.DisplayLiveTest do
  use GymStudioWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias GymStudioWeb.{BarMenu, DisplayLive}

  describe "GET /display" do
    test "renders the slides", %{conn: conn} do
      {:ok, view, html} = live(conn, "/display")

      assert has_element?(view, "#slide-menu")
      assert has_element?(view, "#slide-collab", "Something cool is cooking")

      assert has_element?(
               view,
               "#slide-review img[src='/images/display/review-qr-horsh-tabet.svg']"
             )

      assert html =~ "Scan to leave us a"
    end

    test "is hidden from search engines", %{conn: conn} do
      html = conn |> get("/display") |> html_response(200)

      assert html =~ ~s(<meta name="robots" content="noindex, nofollow")
      refute html =~ ~s(rel="canonical")
    end

    test "shows the first slide before the script loads", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/display")

      assert has_element?(view, "#slide-menu[data-active]")
      refute has_element?(view, "#slide-collab[data-active]")
    end

    test "menu prices come from BarMenu", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/display")

      for item <- BarMenu.items() do
        assert has_element?(view, "#slide-menu .menu-row", item.name)
        assert has_element?(view, "#slide-menu .menu-price", item.price)
      end

      assert has_element?(view, "#slide-menu .menu-row.highlight", "Water")
      assert has_element?(view, "#slide-menu", BarMenu.coming_soon().text)
    end

    test "each slide has one progress dot per slide, with its own dot lit", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/display")

      count =
        view
        |> render()
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("[data-slide]")
        |> Enum.count()

      assert count >= 3
      assert has_element?(view, "#slide-menu .progress i.on:first-child")
      assert has_element?(view, "#slide-review .progress i.on:last-child")
    end

    test "is not linked from the home page", %{conn: conn} do
      html = conn |> get("/") |> html_response(200)
      refute html =~ ~s(href="/display")
    end
  end

  describe "visible_slides/2" do
    setup do
      %{
        ids: fn date ->
          DisplayLive.slides() |> DisplayLive.visible_slides(date) |> Enum.map(& &1.id)
        end
      }
    end

    test "shows holiday hours up to and including Jan 1", %{ids: ids} do
      assert "holiday-hours" in ids.(~D[2026-12-21])
      assert "holiday-hours" in ids.(~D[2027-01-01])
    end

    test "hides holiday hours from Jan 2", %{ids: ids} do
      refute "holiday-hours" in ids.(~D[2027-01-02])
      assert ids.(~D[2027-01-02]) == ["menu", "collab", "review"]
    end

    test "keeps slides without a date" do
      slides = [%{id: "a"}, %{id: "b", show_until: ~D[2020-01-01]}]
      assert DisplayLive.visible_slides(slides, ~D[2026-12-21]) == [%{id: "a"}]
    end
  end

  describe "holiday hours slide" do
    test "lists closed days and short days" do
      slide = Enum.find(DisplayLive.slides(), &(&1.id == "holiday-hours"))
      html = render_component(&DisplayLive.slide/1, slide: slide)

      assert html =~ "Closed"
      assert html =~ "Dec 25"
      assert html =~ "Jan 1"
      assert html =~ "Open until 2 PM"
      assert html =~ "Dec 24"
      assert html =~ "Dec 31"
    end
  end

  test "the review QR file exists" do
    assert File.exists?(
             Path.join([File.cwd!(), "priv/static/images/display/review-qr-horsh-tabet.svg"])
           )
  end

  test "the display is not in the sitemap" do
    sitemap = File.read!(Path.join([File.cwd!(), "priv/static/sitemap.xml"]))
    refute sitemap =~ "/display"
  end
end
