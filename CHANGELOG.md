# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.17.0] - 2026-12-31

### Added
- Previous and next arrows on the reviews (#162)
- Buttons to read more reviews on Google, one per branch

### Changed
- Reviews move on every 7 seconds, and wait while someone is reading or touching them
- Reviews do not move by themselves when the visitor has reduced motion turned on

### Fixed
- The page below the reviews no longer jumps when a longer or shorter review appears
- The first line of a review no longer overlaps the quote mark

## [0.16.0] - 2026-12-28

### Changed
- Hero is shorter (about three quarters of the screen), so the next section shows below it (#160)
- The headline leads the hero and is bigger; the logo stays in the top bar only
- "Built Around You." is easy to read on desktop: the red tint over the photo is gone

### Removed
- Bouncing arrow at the bottom of the hero

## [0.15.0] - 2026-12-28

### Added
- Booking buttons open WhatsApp with "Hi, I want to book my free first session." (#156)
- Plan buttons open WhatsApp with the plan name, e.g. "Hi, I am interested in the Starter plan."
- Call and WhatsApp buttons in each location card

### Changed
- Plan buttons now say "Choose Starter", "Choose Standard" and "Choose Premium"
- The last button on the page says "Book Your Free First Session", same as the first

## [0.14.1] - 2026-12-28

### Added
- Mak Bar on the bar menu, 250 000 LBP (phone menu and studio tablet)

### Changed
- Tablet menu slide is slightly more compact so five items fit

## [0.14.0] - 2026-12-28

### Added
- Top bar links that jump to Why React, Trainers, Plans, Locations and Opening hours (#155)
- Red "Book free session" button in the top bar, on every screen size
- On phones, the links sit behind a menu button
- The link of the section you are in is underlined

## [0.13.1] - 2026-12-28

### Fixed
- Builds and deploys failing because the Tailwind download from GitHub was rejected

## [0.13.0] - 2026-12-21

### Added
- In-studio tablet display at `/display` for the Horsh Tabet bar (#153)
- Slides: bar menu, holiday hours, a members teaser, and a Google review QR code
- Holiday hours hide themselves after Jan 1

## [0.12.0] - 2026-12-21

### Added
- Bar menu page at `/menu` with drink prices, reached by QR code at the bar (#147)
- Same bold poster style as the menu on the studio tablet
- Prices live in one place, shared with the tablet

## [0.11.3] - 2026-12-06

### Fixed
- Search description now names both branches and leads with "React Gym" (#143)
- Structured data lists both branches with their own address, phone, and map location
- Removed the old main phone number (+961 71 104 483), which matched neither branch
- Removed the ignored keywords tag, which listed Sin El Fil as if it were a branch

## [0.11.2] - 2026-12-06

### Removed
- Mario from the trainers section

## [0.11.1] - 2026-11-28

### Added
- "Starting from $22" in the packages section header, the first price on the page (#146)

## [0.11.0] - 2026-09-12

### Added
- Meet the Team section with real trainer photos and bios (#28)
- Trainer photos served from the CDN at 400w/800w, lazy loaded

## [0.10.0] - 2026-09-12

### Added
- Stats section with counters that animate from zero on scroll into view (#144)
- 100+ members and 9 trainers, below the fold between "Why React" and testimonials

## [0.9.0] - 2026-08-20

### Added
- Floating WhatsApp button on landing, gallery, and contact pages (#138)
- Free first session offer in the landing hero, matching `/offer` (#139)
- Real coaching photo from Jal El Dib as the hero background on phones

### Changed
- Simplified the hero: headline, both branch names, offer, one CTA (#140)
- Hero CTA: "Start Your Journey" → "Book Your Free First Session"
- Removed the hero badge, subhead, secondary CTA, and stats row
- Moved the public branch list into `BranchPickerComponent.public_branches/0`

### Fixed
- Docker build failing since May — OTP 27.2 rejected the builds.hex.pm
  certificate chain, so `mix local.hex` could not run (#137)
- Toolchain now Elixir 1.18.4 / OTP 27.3.4. Keep OTP >= 27.3, and use a
  multi-arch Ubuntu tag — CI builds amd64.

## [0.8.8] - 2026-05-10

### Changed
- Extract WhatsApp branch picker modal into reusable `BranchPickerComponent` (#132)
  - Shared component used by both `/links` page and homepage
  - Removes 88 lines of duplicated modal markup

### Fixed
- Dark mode: invisible branch names and phone numbers in WhatsApp "Choose a Branch" modal (#132)
  - Replaced hardcoded `gray-*` / `text-black` classes with DaisyUI semantic tokens (`text-base-content`, `text-base-content/60`, `border-base-300`)
  - Text now correctly adapts to dark theme when OS/browser prefers dark color scheme

## [0.8.7] - 2026-05-03

### Added
- SEO: og:image and twitter:image meta tags across all layouts (#129)
- SEO: sitemap.xml with / and /links pages
- SEO: robots.txt with proper directives and sitemap reference
- SEO: JSON-LD structured data fix (raw output for script tags)

## [0.8.6] - 2026-05-03

### Added
- Campaign landing page at `/offer` for the "Lift Off" marketing campaign (#127)
  - Standalone layout with no nav/footer
  - WhatsApp CTA with pre-filled message to Horsh Tabet branch
  - UTM parameter support (utm_source, utm_campaign, utm_content)
  - noindex meta tag, og tags, canonical URL
  - Mobile-first design — all content above fold on 375×812

## [0.8.5] - 2026-05-02

### Added
- Opening hours section on landing page (Mon–Fri 6 AM–10 PM, Sat 6 AM–2 PM, Sun Closed)
- "Visit Our Website" link on `/links` page (links to site root)

### Changed
- Opening hours copy: "Both" → "All branches"
- Removed bottom note from opening hours section

## [0.8.4] - 2026-05-02

### Added
- Link-in-bio page at `/links` — mobile-first "linktree" style page for Instagram/social sharing
  - React logo and slogan
  - Location buttons linking to Google Maps (Horsh Tabet, Jal El Dib)
  - WhatsApp "Chat with us" button with branch picker modal
  - Instagram icon with follow link
  - Standalone layout (no nav bar or footer)

## [0.8.3] - 2026-05-01

### Changed
- Reduce to 1 photo per branch (Horsh Tabet: kettlebell press, Jal El Dib: stretching)
- Fix mobile auto-scroll to packages section — use scrollLeft instead of scrollIntoView

## [0.8.2] - 2026-05-01

### Changed
- Replace Horsh Tabet branch photos with new training photos (kettlebell press + trap bar row)

## [0.8.1] - 2026-05-01

### Changed
- Replace em dashes with more natural punctuation on landing page (#109)
  - Hero: period split instead of dash
  - 100% Personal section: comma flow instead of dash
  - Ready to Start section: colon instead of dash
- Standard package card: "Flexible scheduling" instead of "Priority booking" (#109)

## [0.8.0] - 2026-04-30

### Added
- Real location photos for both branches on landing page (#95)
  - Horsh Tabet: wide interior shot + cable cross / REACT logo wall
  - Jal El Dib: stretching duo + trainer coaching client
  - Responsive srcset (400w/800w/1200w WebP) with lazy loading
  - Proper alt text for accessibility

## [0.7.0] - 2026-04-30

### Added
- Testimonial carousel with 5 real member reviews (#94, #103)
  - Auto-rotation every 5 seconds
  - Navigation dots with ARIA tablist pattern
  - Keyboard navigation (ArrowLeft/ArrowRight) with circular wrapping
  - Swipe support on touch devices
  - Progressive enhancement: first testimonial visible without JS
  - Accessibility: `aria-roledescription="carousel"`, slide roles, live region

### Changed
- WhatsApp deep links now include pre-filled message: "Hello, can you tell me more about the service you provide at React?" (#94, #103)
  - Applies to all WhatsApp links: hero CTA modal, locations section, footer
- WhatsApp pre-filled message text refined for natural conversation starter

## [0.6.0] - 2026-04-29

### Changed
- Landing page branches are now static (no database query) (#96)
  - Horsh Tabet: Clover Park 4th floor, +961 70 379 764
  - Jal El Dib: Main Street, +961 71 633 970
- All CTA buttons now open a branch selector modal → WhatsApp (#93)
  - "Start Your Journey", "Explore Our Packages", "Get Started", "Get In Touch" all trigger the modal
  - Users pick a branch → opens WhatsApp chat for that location
- Phone numbers in locations section are WhatsApp deep links
- Removed operating hours display from landing page
- Get Directions uses Google Maps search URLs (no coordinates needed)
- Footer branch links now go to WhatsApp instead of anchor links

### Removed
- `format_operating_hours/1` and related helpers from `PageHTML` (unused after removing operating hours)

## [0.5.0] - 2026-04-29

### Changed
- Landing page release: hide auth routes, trainer section, and portal access (#92, #98, #101)
  - Auth routes (`/users/register`, `/users/log-in`) redirect to `/`
  - Trainer section removed from landing page
  - Client/trainer/admin portals accessible but not linked from landing page
- All CTA buttons converted to WhatsApp deep links (#93)
- Phone numbers in locations section link to WhatsApp chat (#97)
- Facebook icon removed from footer (no Facebook page)
- Hero CTAs now anchor to `#packages` and `#contact` sections
- Footer quick links updated: added Packages, removed Trainers
- 29 auth-related tests excluded with `landing_page_auth` tag

### Fixed
- Mobile navbar gap on notched devices (iPhone X+) (#99, #101)
  - Added `viewport-fit=cover` meta tag
  - Safe area padding via CSS utility classes (`pt-safe-top`, `pb-safe-bottom`, `pb-safe-24`, `pb-safe-20`)
  - Bottom nav now accounts for `safe-area-inset-bottom` on notched devices

## [0.4.1] - 2026-04-19

### Fixed
- Mobile bottom nav active tab not updating on LiveView navigation (#90)
  - Changed JS hook to listen for `phx:page-loading-stop` instead of `phx:navigated`
  - `phx:navigated` only fires for `<.link navigate>` links, but bottom nav uses `<.link href>` (redirect-style)
  - Now active state correctly updates on every navigation, including browser back/forward

## [0.4.0] - 2026-04-19

### Added
- Trainer schedule redesign with month grid + hourly day rail for mobile (#86)
- Heat-map density circles on month grid (5 levels, busier = redder)
- Scroll-triggered collapse: month grid collapses into week strip with "Expand ∨" link
- Hourly day rail (6 AM–10 PM) with session cards and open slot cards
- Session cards with 4px left accent bar (red confirmed, amber pending, gray cancelled)
- Status badge pills: CONFIRMED, PENDING, CANCELLED with color-coded styles
- Open slot cards with dashed border and red `+` button (placeholder for #85)
- Stats row: booked · pending · open counts
- Now-line indicator at current time
- Heat-map legend with gradient indicator
- Month navigation with `<` `>` chevrons
- Day selection on month grid loads hourly rail for that day
- `ScheduleCollapse` JS hook with IntersectionObserver for scroll-triggered collapse
- `count_sessions_per_day_for_trainer/4` in Scheduling context for heat-map data
- Flash message container in schedule LiveView

### Changed
- Mobile schedule view completely redesigned from single-day list to month grid + hourly rail
- Desktop 7-day weekly grid unchanged
- Calendar navigation uses month-based instead of week-based on mobile
- Tests updated to use `set_trainer_availability` instead of `time_slot_fixture`

## [0.3.0] - 2026-04-19

### Added
- Glass bottom navigation bar for mobile clients — frosted glass effect, 5-tab layout with pulse FAB for booking (#79, #80, #84)
- Horizontal wordmark logos for navbar, hero, and footer sections (#82)
- Trainer/admin bottom navigation bar with role-specific tabs
- `aria-label` on all navigation tabs for accessibility
- LiveView `navigate` links for SPA-style page transitions (no full reloads)
- Role-specific body padding: `pb-24` for client, `pb-20` for trainer/admin
- iOS safe area support via `env(safe-area-inset-bottom)` on mobile nav
- Pulse animation on booking FAB (plays 3 times then stops)

### Changed
- Replaced old R-icon + "REACT" text with horizontal wordmark SVGs across all layouts
- Removed unused logo assets (20 → 8 files kept)
- Tab label font size increased to 11px for better mobile readability

### Fixed
- Bottom content no longer hidden behind fixed mobile nav bar
- Active tab indicator now uses DaisyUI `text-primary` / `text-base-content` tokens (theme-aware)

## [0.2.1] - 2026-04-12

### Fixed
- Google Maps directions link was double-encoding `query=` parameter, breaking the URL (#78)

## [0.2.0] - 2026-04-12

### Added
- Landing page "Our Locations" section — dynamic branch cards with address, phone, hours, and Google Maps directions (#69)
  - Replaces hardcoded Contact section with DB-driven branch display
  - `format_operating_hours/1` helper groups consecutive days with identical hours
  - Trainer cards show branch badge (red pill)
  - Footer branch names link to #locations section
- Admin branch management + dashboard branch selector (#67)
- Client & trainer views scoped to branch (#68)
- Branches system — multi-location gym support (#65)
  - `branches` table with name, slug, address, capacity, phone, coordinates, operating hours
  - CRUD context (`GymStudio.Branches`) with slug-based lookups
  - Slug is immutable after creation (prevents broken URLs)
  - Unique index on slug for fast lookups
  - Active/inactive branch filtering
  - Seed data: React — Sin El Fil branch
- Admin calendar: nil guard for sessions outside current week view
- Calendar tests: navigate to correct week dynamically

### Added
- Initial Phoenix 1.8 application setup
- User authentication system with email/password and magic links (phx.gen.auth)
- User roles: client, trainer, admin
- Phone number requirement for all users
- Trainer profiles with approval workflow (pending → approved → suspended)
- Client profiles with health notes and emergency contacts
- Session packages system (8, 12, 20 sessions)
  - Admin package assignment
  - Session usage tracking
  - Expiration management
- Training session booking system
  - Client booking requests (pending status)
  - Admin/trainer approval with trainer assignment
  - Session completion and cancellation flows
  - Time slots management
- In-app notification system
  - Real-time notifications via PubSub
  - Booking confirmations, cancellations, reminders
  - Package assignment notifications
  - Trainer approval notifications
- Black & red brand theme (DaisyUI)
- PostgreSQL database configuration with Docker Compose
- Oban for background job processing
- Swoosh for email delivery
- Tailwind CSS with DaisyUI for styling
- Basic telemetry and LiveDashboard integration

### Infrastructure
- Docker Compose configuration for local PostgreSQL
- Project structure for fly.io deployment
