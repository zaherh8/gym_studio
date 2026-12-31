defmodule GymStudioWeb.PageControllerTest do
  use GymStudioWeb.ConnCase

  import GymStudio.AccountsFixtures

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    response = html_response(conn, 200)
    assert response =~ "react-wordmark"
    assert response =~ "Private Training."
    assert response =~ "Built Around You."
  end

  # The section now renders from static data in PageController, so an approved
  # DB trainer must NOT leak onto the public page while the portal is still
  # gated behind #92.
  test "GET / trainers section ignores database records", %{conn: conn} do
    admin = user_fixture(%{role: :admin})

    trainer =
      trainer_fixture(%{
        bio: "Expert in strength training",
        specializations: ["Strength", "HIIT"]
      })

    GymStudio.Accounts.approve_trainer(trainer, admin)

    conn = get(conn, ~p"/")
    response = html_response(conn, 200)
    assert response =~ "Meet Your"
    refute response =~ "Expert in strength training"
  end

  describe "static branches" do
    test "GET / displays static branch data in Our Locations section", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # Horsh Tabet branch
      assert response =~ "Horsh Tabet"
      assert response =~ "Clover Park, 4th floor"
      assert response =~ "+961 70 379 764"
      assert response =~ "https://wa.me/96170379764"

      # Jal El Dib branch
      assert response =~ "Jal El Dib"
      assert response =~ "Main Street"
      assert response =~ "+961 71 633 970"
      assert response =~ "https://wa.me/96171633970"
    end

    test "GET / shows Get Directions links for each branch", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ "Get Directions"
      assert response =~ "place/33.8709"
      assert response =~ "place/33.9069"
    end

    test "GET / displays opening hours section", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # Opening hours section
      assert response =~ "Opening Hours"
      assert response =~ "When We're"
      assert response =~ "Monday – Friday"
      assert response =~ "6:00 AM – 10:00 PM"
      assert response =~ "Saturday"
      assert response =~ "6:00 AM – 2:00 PM"
      assert response =~ "Sunday"
      assert response =~ "Closed"
      # All branches schedule
      assert response =~ "All branches follow the same schedule"
    end

    test "GET / does not display DB-driven operating_hours", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # The old DB-driven operating_hours field should not be rendered
      refute response =~ "operating_hours"
    end

    test "GET / location cards link to WhatsApp with the default message", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # The WhatsApp button in each location card is a general "contact us",
      # so it keeps the default message (#156).
      assert response =~
               ~s(href="https://wa.me/96170379764?text=Hello%2C%20can%20you%20tell%20me%20more%20about%20the%20service%20you%20provide%20at%20React%3F")

      assert response =~
               ~s(href="https://wa.me/96171633970?text=Hello%2C%20can%20you%20tell%20me%20more%20about%20the%20service%20you%20provide%20at%20React%3F")
    end
  end

  describe "branch photos" do
    test "GET / renders branch photos with responsive srcset", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # Horsh Tabet photo
      assert response =~ "horsh-tabet-kettlebell-400w.webp 400w"
      assert response =~ "horsh-tabet-kettlebell-800w.webp 800w"
      assert response =~ "horsh-tabet-kettlebell-1200w.webp 1200w"

      # Jal El Dib photo
      assert response =~ "jal-el-dib-stretching-400w.webp 400w"
      assert response =~ "jal-el-dib-stretching-800w.webp 800w"
      assert response =~ "jal-el-dib-stretching-1200w.webp 1200w"
    end

    test "GET / branch photos have lazy loading and async decoding", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ ~s(loading="lazy")
      assert response =~ ~s(decoding="async")
    end

    test "GET / branch photos have descriptive alt text", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ "React Gym Horsh Tabet member performing kettlebell press"
      assert response =~ "React Gym Jal El Dib smiling client"
    end

    test "GET / branch photos use plain img tags without picture wrapper", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # Scoped to the branch photos themselves. The page-wide assertion this
      # used to make broke once the hero adopted <picture> to serve a
      # different photo to phones — that is the hero's concern, not this one.
      branch_photos =
        response
        |> String.split("horsh-tabet-kettlebell")
        |> Enum.drop(1)
        |> Enum.join()

      refute branch_photos =~ "<picture>"
      refute response =~ ~s(type="image/webp")
      assert response =~ "sizes=\"(max-width: 640px) 400px, 800px\""
    end
  end

  describe "stats section" do
    test "GET / renders the counters with their targets", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      assert response =~ ~s(data-count-up)
      assert response =~ ~s(data-count-to="100")
      assert response =~ ~s(data-count-suffix="+")
      assert response =~ ~s(data-count-to="9")
      assert response =~ "Happy Members"
      assert response =~ "Expert Trainers"
    end

    test "GET / counters read as zero before JS runs", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # The server-rendered value is the pre-animation state, so the section is
      # still coherent without JS, behind an ad blocker, or before the bundle
      # loads — rather than rendering empty and popping in.
      [_, after_members | _] = String.split(response, ~s(data-count-to="100"))
      assert after_members =~ ~r/\A[^<]*>\s*0\+/s

      [_, after_trainers | _] = String.split(response, ~s(data-count-to="9"))
      assert after_trainers =~ ~r/\A[^<]*>\s*0\s*</s
    end

    test "GET / stats stay out of the hero", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # #140 cut the hero stats row to keep one promise and one CTA. The
      # counters live below the fold; this guards against them creeping back.
      [hero | _] = String.split(response, "Why React Gym?")
      refute hero =~ "data-count-up"
      refute hero =~ "Happy Members"
    end
  end

  describe "trainers section" do
    test "GET / renders every trainer with a photo", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      for slug <- ~w(elio lynn sandy chris maroun) do
        assert response =~ "/images/trainers/#{slug}-400w.jpg 400w"
        assert response =~ "/images/trainers/#{slug}-800w.jpg 800w"
      end

      for name <- ~w(Elio Lynn Sandy Chris Maroun) do
        assert response =~ name
      end
    end

    test "GET / no longer lists Mario", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      [_, rest | _] = String.split(response, ~s(id="trainers"))
      [section | _] = String.split(rest, ~s(id="packages"))

      refute section =~ "Mario"
      refute section =~ "trainers/mario-"
      refute response =~ "HYROX"
    end

    test "GET / leads with Elio, then Lynn", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      [_, rest | _] = String.split(response, ~s(id="trainers"))
      [section | _] = String.split(rest, ~s(id="packages"))

      # Elio is founder and head of training, so he leads. Order below that is
      # not a ranking, but the first two are deliberate.
      order =
        ~w(elio lynn sandy chris maroun)
        |> Enum.map(fn slug ->
          {slug, :binary.match(section, "trainers/#{slug}-") |> elem(0)}
        end)

      positions = Enum.map(order, &elem(&1, 1))
      assert positions == Enum.sort(positions)
    end

    test "GET / renders the bios that exist", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      assert response =~ "four years of experience in personal training"
      assert response =~ "Sports Science at UA University"
      assert response =~ "React&#39;s founder and head of training"
      assert response =~ "Step Ahead Sports School"
      assert response =~ "CFSC certified at Levels 1 and 2"

      # Elio is the one who ties the studios together: supervising training and
      # signing off on programmes, not just a title.
      assert response =~ "supervises training across both studios"
      assert response =~ "signs off on client programmes"

      # Credentials that say nothing about how someone trains clients.
      refute response =~ "management degree"
      refute response =~ "Bachelor"
    end

    test "GET / the carousel keeps the first card off the screen edge", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # The track bleeds edge to edge with -mx-4/px-4 so cards can scroll past
      # the container. Without scroll-px-4 the snap lands on the padding edge
      # and the first card sits flush against the phone bezel.
      assert response =~ "scroll-px-4"
    end

    test "GET / specializations exclude the job title itself", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      [_, rest | _] = String.split(response, ~s(id="trainers"))
      [section | _] = String.split(rest, ~s(id="packages"))

      # Every trainer here is a personal trainer, so listing it says nothing.
      # Specializations are for what distinguishes one from another.
      refute section =~ "Personal Training ·"
      refute section =~ "· Personal Training"

      # The distinguishing ones are still there.
      assert section =~ "Post-Rehabilitation"
      assert section =~ "Special Populations"
    end

    test "GET / omits the specializations line when the list is empty", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # A trainer without specializations should not render an empty red line
      # where they would go.
      refute response =~ ~s(<p class="text-primary font-medium text-sm mb-2"></p>)
    end

    test "GET / omits the bio paragraph for trainers without one", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # A trainer without a bio should render name, photo, and specializations
      # rather than an empty paragraph.
      refute response =~ ~s(<p class="text-gray-600 text-sm leading-relaxed"></p>)
    end

    test "GET / trainer cards carry no branch badge", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # Trainers move between studios, so a branch on the card dates quickly.
      [_, rest | _] = String.split(response, ~s(id="trainers"))
      [section | _] = String.split(rest, ~s(id="packages"))

      refute section =~ "badge-primary"
      refute section =~ "Horsh Tabet"
      refute section =~ "Jal El Dib"
    end

    test "GET / trainers render as a scroll-snap carousel", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # Traffic is almost entirely mobile, where a grid stacks into a long
      # column. The swipe is native CSS so it works before the bundle loads.
      assert response =~ "data-trainer-carousel"
      assert response =~ "data-trainer-track"
      assert response =~ "snap-x"
      assert response =~ "snap-mandatory"

      slides = response |> String.split("data-trainer-slide") |> length() |> Kernel.-(1)
      assert slides == 5

      dots = response |> String.split("data-trainer-dot") |> length() |> Kernel.-(1)
      assert dots == 5
    end

    test "GET / carousel slides are narrower than the viewport on mobile", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # A partial next card is what signals the row is swipeable at all.
      assert response =~ "w-[78%]"
    end

    test "GET / trainer photos are lazy loaded with explicit dimensions", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      [_, rest | _] = String.split(response, ~s(id="trainers"))
      [section | _] = String.split(rest, ~s(id="packages"))

      # Width/height prevent layout shift as the images load in.
      assert section =~ ~s(loading="lazy")
      assert section =~ ~s(width="800")
      assert section =~ ~s(height="1066")
    end
  end

  describe "packages pricing (#146)" do
    test "GET / shows the entry price inside the packages section", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      [_, rest | _] = String.split(response, ~s(id="packages"))
      [section | _] = String.split(rest, "</section>")

      assert section =~ "data-packages-from"
      assert section =~ "Starting from"
      assert section =~ "$22"
    end

    test "GET / entry price sits in the header, before the cards", %{conn: conn} do
      response = conn |> get(~p"/") |> html_response(200)

      # Read before the visitor starts comparing plans, not after.
      {price_at, _} = :binary.match(response, "data-packages-from")
      {cards_at, _} = :binary.match(response, ~s(id="packages-carousel"))
      assert price_at < cards_at
    end
  end

  describe "testimonials" do
    test "GET / renders all testimonial authors", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ "Arline Atamian"
      assert response =~ "Joseph Rehayem"
      assert response =~ "Christelle Fawaz"
      assert response =~ "Youssef Khouzami"
      assert response =~ "Nader Abou Nader"
    end

    test "GET / includes carousel container with data attribute", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ "data-testimonial-carousel"
    end

    test "GET / renders correct number of slides", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # 5 slides with data-slide attribute
      slide_count = response |> String.split("data-slide") |> length() |> Kernel.-(1)
      assert slide_count == 5
    end
  end

  describe "WhatsApp CTA modal" do
    test "GET / includes the branch selector modal", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      assert response =~ "whatsapp-modal"
      assert response =~ "Choose a Branch"
    end

    test "GET / CTA buttons trigger modal instead of anchor links", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # CTAs should use onclick to open modal, not href="#contact" or href="#packages"
      assert response =~ "document.getElementById('whatsapp-modal').showModal()"

      # Should not have anchor links to #contact
      refute response =~ ~s(href="#contact")
    end
  end

  describe "top bar (#155)" do
    setup %{conn: conn} do
      %{doc: conn |> get(~p"/") |> html_response(200) |> LazyHTML.from_document()}
    end

    test "links to each section, and every target exists on the page", %{doc: doc} do
      for {label, id} <- GymStudioWeb.Layouts.landing_sections() do
        links = LazyHTML.query(doc, ~s([data-landing-nav] a[href="##{id}"]))

        # One in the desktop row, one in the phone menu.
        assert Enum.count(links) == 2, "expected two links to ##{id}"
        assert LazyHTML.text(links) =~ label
        assert Enum.count(LazyHTML.query(doc, ~s(section[id="#{id}"]))) == 1
      end
    end

    test "has a booking button that opens the branch chooser", %{doc: doc} do
      button = LazyHTML.query(doc, "[data-landing-nav] button[data-nav-book]")

      assert LazyHTML.text(button) =~ "Book free session"

      assert LazyHTML.attribute(button, "onclick") ==
               ["document.getElementById('whatsapp-modal').showModal()"]

      assert Enum.count(LazyHTML.query(doc, "dialog#whatsapp-modal")) == 1
    end

    test "puts the links behind a menu button on phones", %{doc: doc} do
      assert Enum.count(LazyHTML.query(doc, "[data-landing-nav] details[data-nav-menu] summary")) ==
               1

      assert Enum.count(LazyHTML.query(doc, "details[data-nav-menu] a[data-nav-link]")) ==
               length(GymStudioWeb.Layouts.landing_sections())
    end

    test "only shows on the home page", %{conn: conn} do
      html = conn |> get(~p"/offline") |> html_response(200)
      refute html =~ "data-landing-nav"
    end
  end

  describe "booking buttons and WhatsApp messages (#156)" do
    setup %{conn: conn} do
      %{doc: conn |> get(~p"/") |> html_response(200) |> LazyHTML.from_document()}
    end

    defp message_buttons(doc, message) do
      LazyHTML.query(doc, ~s(button[data-wa-message="#{message}"]))
    end

    test "hero, top bar and final call to action send the booking message", %{doc: doc} do
      buttons = message_buttons(doc, "Hi, I want to book my free first session.")

      assert Enum.count(buttons) == 3

      for onclick <- LazyHTML.attribute(buttons, "onclick") do
        assert onclick == "document.getElementById('whatsapp-modal').showModal()"
      end
    end

    test "the main booking label is the same in the hero and the final call to action", %{
      doc: doc
    } do
      labels =
        doc
        |> LazyHTML.query("button[data-wa-message]")
        |> Enum.map(&(&1 |> LazyHTML.text() |> String.trim()))

      assert Enum.count(labels, &(&1 == "Book Your Free First Session")) == 2
      # Short form: the full label does not fit a phone header.
      assert "Book free session" in labels
      refute LazyHTML.text(doc) =~ "Get In Touch"
    end

    test "each plan button names its plan in the label and the message", %{doc: doc} do
      for plan <- ["Starter", "Standard", "Premium"] do
        button = message_buttons(doc, "Hi, I am interested in the #{plan} plan.")

        assert Enum.count(button) == 1
        assert String.trim(LazyHTML.text(button)) == "Choose #{plan}"
      end
    end

    test "messages do not name a branch", %{doc: doc} do
      for message <-
            LazyHTML.attribute(LazyHTML.query(doc, "[data-wa-message]"), "data-wa-message") do
        refute message =~ "Horsh Tabet"
        refute message =~ "Jal El Dib"
      end
    end

    test "each location card has a call link and a WhatsApp link to its own number", %{doc: doc} do
      assert LazyHTML.attribute(LazyHTML.query(doc, "#locations a[data-branch-call]"), "href") ==
               ["tel:+96170379764", "tel:+96171633970"]

      assert LazyHTML.attribute(
               LazyHTML.query(doc, "#locations a[data-branch-call]"),
               "aria-label"
             ) ==
               ["Call Horsh Tabet", "Call Jal El Dib"]

      whatsapp = LazyHTML.query(doc, "#locations a[data-branch-whatsapp]")

      assert [horsh_tabet, jal_el_dib] = LazyHTML.attribute(whatsapp, "href")
      assert horsh_tabet =~ "https://wa.me/96170379764?text=Hello"
      assert jal_el_dib =~ "https://wa.me/96171633970?text=Hello"
    end
  end

  describe "hero (#160)" do
    setup %{conn: conn} do
      %{doc: conn |> get(~p"/") |> html_response(200) |> LazyHTML.from_document()}
    end

    test "the headline is the page's only main heading", %{doc: doc} do
      h1 = LazyHTML.query(doc, "h1")

      assert Enum.count(h1) == 1
      assert LazyHTML.text(h1) =~ "Private Training."
      assert LazyHTML.text(h1) =~ "Built Around You."
    end

    test "is shorter than the screen and has no second logo", %{doc: doc} do
      hero = LazyHTML.query(doc, "section:has(h1)")

      assert [class] = LazyHTML.attribute(hero, "class")
      assert class =~ "min-h-[min(76svh,700px)]"
      refute class =~ "min-h-screen"

      # The logo sits in the top bar; the hero does not repeat it.
      assert Enum.empty?(LazyHTML.query(hero, "img[alt='React']"))

      assert Enum.count(
               LazyHTML.query(doc, "header img[alt='React'], header img[alt='React Gym']")
             ) >= 1
    end

    test "keeps the offer and the booking button", %{doc: doc} do
      hero = LazyHTML.query(doc, "section:has(h1)")

      assert LazyHTML.text(hero) =~ "Your first session is on us."
      assert LazyHTML.text(hero) =~ "Jal El Dib & Horsh Tabet"

      assert hero |> LazyHTML.query("button[data-wa-message]") |> LazyHTML.text() |> String.trim() ==
               "Book Your Free First Session"
    end
  end

  describe "reviews carousel (#162)" do
    setup %{conn: conn} do
      %{doc: conn |> get(~p"/") |> html_response(200) |> LazyHTML.from_document()}
    end

    test "has previous and next arrows and keeps the dots", %{doc: doc} do
      carousel = LazyHTML.query(doc, "#reviews [data-testimonial-carousel]")

      assert LazyHTML.attribute(LazyHTML.query(carousel, "button[data-prev]"), "aria-label") ==
               ["Previous review"]

      assert LazyHTML.attribute(LazyHTML.query(carousel, "button[data-next]"), "aria-label") ==
               ["Next review"]

      assert Enum.count(LazyHTML.query(carousel, "button[data-dot]")) == 5
    end

    test "shows the first review and hides the rest from screen readers", %{doc: doc} do
      slides = LazyHTML.query(doc, "#reviews [data-slide]")

      assert LazyHTML.attribute(slides, "aria-hidden") == [
               "false",
               "true",
               "true",
               "true",
               "true"
             ]
    end

    test "stays silent for screen readers while it advances by itself", %{doc: doc} do
      assert LazyHTML.attribute(LazyHTML.query(doc, "#reviews [data-live]"), "aria-live") == [
               "off"
             ]
    end

    test "links to each branch's Google page in a new tab", %{doc: doc} do
      links = LazyHTML.query(doc, "#reviews a[data-google-reviews]")

      assert LazyHTML.attribute(links, "href") == [
               "https://g.page/r/CT7hOB0BEXGQEBM",
               "https://share.google/xmx3ARSJF6rDCb1kg"
             ]

      assert LazyHTML.attribute(links, "aria-label") == [
               "Google reviews for Horsh Tabet",
               "Google reviews for Jal El Dib"
             ]

      assert LazyHTML.attribute(links, "target") == ["_blank", "_blank"]
      assert LazyHTML.text(LazyHTML.query(doc, "#reviews")) =~ "Read more reviews on Google"
    end
  end
end
