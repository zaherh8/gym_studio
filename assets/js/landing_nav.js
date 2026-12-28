/**
 * Landing page top bar (#155).
 *
 * The bar works without this module: links are plain anchors and the phone
 * menu is a native <details>. This adds two things:
 *
 *   1. marks the link of the section in view with aria-current="true"
 *   2. closes the phone menu after a tap, on Escape, or on a tap outside
 */

export function init() {
  const nav = document.querySelector("[data-landing-nav]")
  if (!nav) return

  const header = nav.closest("header")
  const menu = nav.querySelector("[data-nav-menu]")
  const links = Array.from(nav.querySelectorAll("[data-nav-link]"))
  const sections = [...new Set(links.map(link => link.dataset.navLink))]
    .map(id => document.getElementById(id))
    .filter(Boolean)

  // --- Phone menu -----------------------------------------------------------
  if (menu) {
    const close = () => menu.removeAttribute("open")

    links.forEach(link => link.addEventListener("click", close))
    nav.querySelector("[data-nav-book]")?.addEventListener("click", close)

    document.addEventListener("keydown", event => {
      if (event.key === "Escape" && menu.open) {
        close()
        menu.querySelector("summary")?.focus()
      }
    })
    document.addEventListener("click", event => {
      if (menu.open && !menu.contains(event.target)) close()
    })
  }

  // --- Current section ------------------------------------------------------
  if (sections.length === 0) return

  let current = null
  let queued = false

  function update() {
    queued = false
    // The line just under the sticky bar: the section crossing it is "current".
    const line = (header ? header.getBoundingClientRect().bottom : 0) + 32
    const active = sections.find(section => {
      const rect = section.getBoundingClientRect()
      return rect.top <= line && rect.bottom > line
    })
    const id = active ? active.id : null
    if (id === current) return
    current = id

    links.forEach(link => {
      if (link.dataset.navLink === id) link.setAttribute("aria-current", "true")
      else link.removeAttribute("aria-current")
    })
  }

  function onScroll() {
    if (queued) return
    queued = true
    requestAnimationFrame(update)
  }

  window.addEventListener("scroll", onScroll, {passive: true})
  window.addEventListener("resize", onScroll, {passive: true})
  update()
}
