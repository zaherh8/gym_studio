defmodule GymStudioWeb.MenuLiveTest do
  use GymStudioWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  describe "bar menu (#147)" do
    test "renders every item with its price", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/menu")

      for {name, price} <- [
            {"Gatorade", "300 000 LBP"},
            {"Small Gatorade", "200 000 LBP"},
            {"Coffee", "200 000 LBP"},
            {"Mak Bar", "250 000 LBP"}
          ] do
        assert html =~ name
        assert html =~ price
      end
    end

    test "water is free and highlighted", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/menu")

      assert html =~ "Water"
      assert html =~ "Free 😃"
      assert html =~ "Stay Hydrated!"
    end

    test "teases the protein snacks", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/menu")

      assert html =~ "data-menu-coming-soon"
      assert html =~ "Stay tuned for our protein snacks"
      assert html =~ "🔜"
    end

    test "lists exactly five items", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/menu")

      items = html |> String.split("data-menu-item") |> length() |> Kernel.-(1)
      assert items == 5
    end

    test "prices never wrap across lines", %{conn: conn} do
      html = conn |> get(~p"/menu") |> html_response(200)

      # "300 000 LBP" breaking after "300" on a narrow phone reads as a
      # different price.
      assert html =~ ~s(class="menu-price")
      assert html =~ ~r/\.menu-price \{[^}]*white-space: nowrap/
    end

    test "prices come from BarMenu", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/menu")

      for item <- GymStudioWeb.BarMenu.items() do
        assert has_element?(view, "[data-menu-item]", item.name)
        assert has_element?(view, ".menu-price", item.price)
      end

      assert has_element?(view, "[data-menu-item].highlight", "Water")
    end

    test "uses the standalone layout with no site nav", %{conn: conn} do
      {:ok, _lv, html} = live(conn, ~p"/menu")

      refute html =~ "sticky top-0"
      refute html =~ "Contact us on WhatsApp"
    end

    test "is not indexed by search engines", %{conn: conn} do
      html = conn |> get(~p"/menu") |> html_response(200)

      assert html =~ ~s(<meta name="robots" content="noindex, nofollow">)
      assert html =~ ~s(rel="canonical")
      assert html =~ "/menu"
    end
  end
end
