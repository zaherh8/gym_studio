// In-studio tablet display (/display).
//
// Rotation and the clock run in the browser, so both keep going when the wifi
// drops. The server only re-renders when the slide list changes (a dated slide
// expiring, or a deploy), and `updated()` picks up from there.

const DEFAULT_SECONDS = 10
const CLOCK_MS = 15_000

const clockFormat = new Intl.DateTimeFormat("en-US", {
  hour: "numeric",
  minute: "2-digit",
  hour12: true,
  timeZone: "Asia/Beirut",
})

export const DisplayRotator = {
  mounted() {
    this.index = 0
    this.show(0)
    this.renderClock()
    this.clockTimer = setInterval(() => this.renderClock(), CLOCK_MS)

    this.onVisibility = () => {
      if (document.visibilityState === "visible") this.keepAwake()
    }
    document.addEventListener("visibilitychange", this.onVisibility)
    this.keepAwake()
  },

  updated() {
    this.show(this.index)
    this.renderClock()
  },

  destroyed() {
    clearTimeout(this.slideTimer)
    clearInterval(this.clockTimer)
    document.removeEventListener("visibilitychange", this.onVisibility)
  },

  slides() {
    return Array.from(this.el.querySelectorAll("[data-slide]"))
  },

  show(index) {
    const slides = this.slides()
    if (slides.length === 0) return

    this.index = ((index % slides.length) + slides.length) % slides.length
    slides.forEach((slide, i) => slide.toggleAttribute("data-active", i === this.index))

    const seconds = Number(slides[this.index].dataset.seconds) || DEFAULT_SECONDS
    clearTimeout(this.slideTimer)
    this.slideTimer = setTimeout(() => this.show(this.index + 1), seconds * 1000)
  },

  renderClock() {
    const time = clockFormat.format(new Date())
    this.el.querySelectorAll("[data-clock]").forEach(el => { el.textContent = time })
  },

  // Ask the browser not to dim the screen. Not every browser supports this;
  // the tablet's own display settings are the fallback.
  async keepAwake() {
    try {
      if ("wakeLock" in navigator) await navigator.wakeLock.request("screen")
    } catch (_error) {
      // Denied or unsupported: nothing to do.
    }
  },
}
