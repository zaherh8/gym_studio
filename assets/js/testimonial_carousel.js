/**
 * Reviews carousel on the landing page (#162).
 *
 * Moves to the next review every 7 seconds, but never while someone is
 * reading it: it waits while the mouse is over it, while it has keyboard
 * focus, while a finger is on it, and while it is off screen. It does not
 * auto-advance at all when the visitor asked for reduced motion.
 *
 * Once the visitor picks a review themselves (arrows, dots, swipe, arrow
 * keys) it stops advancing for good: they are in control now.
 */

const INTERVAL_MS = 7000
const SWIPE_MIN_PX = 50

function initCarousel(el) {
  const slides = Array.from(el.querySelectorAll("[data-slide]"))
  const dots = Array.from(el.querySelectorAll("[data-dot]"))
  const live = el.querySelector("[data-live]")
  const total = slides.length
  if (total === 0) return

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)")

  let current = 0
  let timer = null
  let userStopped = false
  let visible = false
  let hovering = false
  let focused = false
  let touching = false

  function goTo(index) {
    current = (index + total) % total
    slides.forEach((slide, i) => {
      const active = i === current
      slide.classList.toggle("opacity-100", active)
      slide.classList.toggle("opacity-0", !active)
      slide.classList.toggle("pointer-events-none", !active)
      slide.setAttribute("aria-hidden", String(!active))
    })
    dots.forEach((dot, i) => {
      const active = i === current
      dot.classList.toggle("bg-primary", active)
      dot.classList.toggle("bg-gray-300", !active)
      dot.setAttribute("aria-selected", String(active))
    })
  }

  function shouldRun() {
    return (
      total > 1 &&
      visible &&
      !userStopped &&
      !hovering &&
      !focused &&
      !touching &&
      !reducedMotion.matches
    )
  }

  function stop() {
    clearInterval(timer)
    timer = null
  }

  // Restarting gives a full interval, so a review is never cut short right
  // after the visitor stops reading the previous one.
  function sync() {
    if (!shouldRun()) return stop()
    if (!timer) timer = setInterval(() => goTo(current + 1), INTERVAL_MS)
  }

  // The visitor chose a review: show it, stop advancing, and let screen
  // readers announce it (auto-advance stays silent).
  function navigate(index) {
    userStopped = true
    stop()
    if (live) live.setAttribute("aria-live", "polite")
    goTo(index)
  }

  el.querySelector("[data-prev]")?.addEventListener("click", () => navigate(current - 1))
  el.querySelector("[data-next]")?.addEventListener("click", () => navigate(current + 1))
  dots.forEach((dot, i) => dot.addEventListener("click", () => navigate(i)))

  function onKeydown(event) {
    if (event.key === "ArrowLeft") navigate(current - 1)
    else if (event.key === "ArrowRight") navigate(current + 1)
  }
  el.addEventListener("keydown", onKeydown)

  // Mouse only: on a touch screen "enter" fires on tap and "leave" may never
  // follow, which would leave the carousel paused forever.
  el.addEventListener("pointerenter", event => {
    if (event.pointerType !== "mouse") return
    hovering = true
    sync()
  })
  el.addEventListener("pointerleave", event => {
    if (event.pointerType !== "mouse") return
    hovering = false
    sync()
  })

  el.addEventListener("focusin", () => {
    focused = true
    sync()
  })
  el.addEventListener("focusout", event => {
    if (el.contains(event.relatedTarget)) return
    focused = false
    sync()
  })

  let startX = 0
  let startY = 0

  el.addEventListener(
    "touchstart",
    event => {
      startX = event.touches[0].clientX
      startY = event.touches[0].clientY
      touching = true
      sync()
    },
    {passive: true}
  )
  el.addEventListener(
    "touchend",
    event => {
      touching = false
      const dx = event.changedTouches[0].clientX - startX
      const dy = event.changedTouches[0].clientY - startY
      const swiped = Math.abs(dx) >= SWIPE_MIN_PX && Math.abs(dx) > Math.abs(dy)
      if (swiped) navigate(dx < 0 ? current + 1 : current - 1)
      else sync()
    },
    {passive: true}
  )
  el.addEventListener(
    "touchcancel",
    () => {
      touching = false
      sync()
    },
    {passive: true}
  )

  reducedMotion.addEventListener?.("change", sync)

  // Only advance while the carousel is on screen.
  const visibilityObserver = new IntersectionObserver(
    entries => {
      visible = entries[0].isIntersecting
      sync()
    },
    {threshold: 0.3}
  )
  visibilityObserver.observe(el)

  goTo(0)
}

export function init() {
  const el = document.querySelector("[data-testimonial-carousel]")
  if (el) initCarousel(el)
}
