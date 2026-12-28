/**
 * WhatsApp messages that say what the visitor wants (#156).
 *
 * A button that opens the branch picker can carry `data-wa-message`. When it
 * is tapped, the picker's WhatsApp links open with that message. Closing the
 * picker puts the default message back, so a button without the attribute
 * (the floating WhatsApp button) always sends the default.
 *
 * Without this module the picker still works: every link keeps the default
 * message it was rendered with.
 *
 * Listeners sit on `document` so this also covers LiveView pages, where the
 * picker can be rendered after this runs.
 */

const LINKS = 'a[href^="https://wa.me/"]'

function setMessage(dialog, message) {
  dialog.querySelectorAll(LINKS).forEach(link => {
    if (!link.dataset.waDefaultHref) link.dataset.waDefaultHref = link.href
    const url = new URL(link.href)
    link.href = `${url.origin}${url.pathname}?text=${encodeURIComponent(message)}`
  })
}

function restoreDefault(dialog) {
  dialog.querySelectorAll(`${LINKS}[data-wa-default-href]`).forEach(link => {
    link.href = link.dataset.waDefaultHref
  })
}

export function init() {
  document.addEventListener("click", event => {
    const opener = event.target.closest?.("[data-wa-message]")
    if (!opener) return
    const dialog = document.getElementById(opener.dataset.waModal || "whatsapp-modal")
    if (dialog) setMessage(dialog, opener.dataset.waMessage)
  })

  // `close` does not bubble, so listen in the capture phase.
  document.addEventListener(
    "close",
    event => {
      if (event.target instanceof HTMLDialogElement) restoreDefault(event.target)
    },
    true
  )
}
