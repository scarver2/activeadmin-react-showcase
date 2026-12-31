// app/frontend/components/FocusInspector.tsx
import { useEffect, useState } from "react"

export default function FocusInspector() {
  const [enabled, setEnabled] = useState(false)
  const [summary, setSummary] = useState("")
  useEffect(() => {
    if (!enabled) return
    function measure() {
      const element = document.activeElement as HTMLElement
      const bounds = element.getBoundingClientRect()
      const role = element.getAttribute("role") ?? element.localName
      const flags = ["prefers-reduced-motion: reduce", "forced-colors: active", "pointer: coarse"]
        .filter(query => window.matchMedia(`(${query})`).matches)
      setSummary([role, `${Math.round(bounds.width)} × ${Math.round(bounds.height)} CSS px`, ...flags].join(" · "))
    }
    measure()
    document.addEventListener("focusin", measure)
    return () => document.removeEventListener("focusin", measure)
  }, [enabled])

  return <div>
    <button type="button" className="min-h-11 rounded border px-4 py-3" aria-pressed={enabled} onClick={() => setEnabled(!enabled)}>
      Inspect keyboard focus
    </button>
    {enabled && <p className="my-2" data-testid="focus-readout">Focused control · {summary}</p>}
  </div>
}
