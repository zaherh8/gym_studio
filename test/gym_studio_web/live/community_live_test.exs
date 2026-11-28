defmodule GymStudioWeb.CommunityLiveTest do
  # Not async: these tests flip application config.
  use GymStudioWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias GymStudioWeb.CommunityLive

  defp put_env(key, value) do
    previous = Application.fetch_env(:gym_studio, key)
    Application.put_env(:gym_studio, key, value)

    on_exit(fn ->
      case previous do
        {:ok, v} -> Application.put_env(:gym_studio, key, v)
        :error -> Application.delete_env(:gym_studio, key)
      end
    end)
  end

  describe "while disabled (the shipped default)" do
    test "the flag is off by default" do
      refute CommunityLive.enabled?()
    end

    test "/community returns 404", %{conn: conn} do
      assert_error_sent 404, fn -> get(conn, ~p"/community") end
    end

    test "the footer does not link to it", %{conn: conn} do
      html = conn |> get(~p"/") |> html_response(200)
      refute html =~ ~s(href="/community")
    end
  end

  describe "while enabled" do
    setup do
      put_env(:community_enabled, true)
    end

    test "the footer links to it", %{conn: conn} do
      html = conn |> get(~p"/") |> html_response(200)
      assert html =~ ~s(href="/community")
    end

    test "shows an empty state while no album has photos", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/community")

      assert html =~ "Life at"
      assert html =~ "data-community-empty"
      refute html =~ "data-community-album"
    end

    test "groups albums under Classes and Events", %{conn: conn} do
      put_env(:community_albums, [
        %{
          category: "Classes",
          title: "Yoga",
          photos: [CommunityLive.photo("community/yoga-1", "Yoga class")]
        },
        %{
          category: "Events",
          title: "Halloween",
          photos: [CommunityLive.photo("community/halloween-1", "Halloween night")]
        }
      ])

      {:ok, _lv, html} = live(conn, ~p"/community")

      assert html =~ ~s(data-community-category="Classes")
      assert html =~ ~s(data-community-category="Events")
      assert html =~ ~s(data-community-album="Yoga")
      assert html =~ ~s(data-community-album="Halloween")
      refute html =~ "data-community-empty"
    end

    test "skips albums that have no photos yet", %{conn: conn} do
      put_env(:community_albums, [
        %{
          category: "Classes",
          title: "Stretching",
          photos: [CommunityLive.photo("community/stretching-1", "Stretching")]
        },
        %{category: "Classes", title: "Yoga", photos: []},
        %{category: "Events", title: "Halloween", photos: []}
      ])

      {:ok, _lv, html} = live(conn, ~p"/community")

      assert html =~ ~s(data-community-album="Stretching")
      refute html =~ ~s(data-community-album="Yoga")
      # A category with no photographed albums is dropped entirely.
      refute html =~ ~s(data-community-category="Events")
    end

    test "photos are responsive and lazy loaded", %{conn: conn} do
      put_env(:community_albums, [
        %{
          category: "Classes",
          title: "Yoga",
          photos: [CommunityLive.photo("community/yoga-1", "Yoga class")]
        }
      ])

      {:ok, _lv, html} = live(conn, ~p"/community")

      assert html =~ "/images/community/yoga-1-400w.jpg 400w"
      assert html =~ "/images/community/yoga-1-800w.jpg 800w"
      assert html =~ ~s(loading="lazy")
      assert html =~ ~s(alt="Yoga class")
    end
  end
end
