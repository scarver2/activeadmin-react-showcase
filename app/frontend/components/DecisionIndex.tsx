// app/frontend/components/DecisionIndex.tsx
import { useState } from "react"

export default function DecisionIndex({ rows }: { rows: [number, string, string, string][] }) {
  const [query, setQuery] = useState("")
  const visible = rows.filter(row => row.join(" ").toLowerCase().includes(query.toLowerCase()))
  return <>
    <label>Find a decision <input type="search" value={query} onChange={event => setQuery(event.target.value)} /></label>
    <p role="status">{visible.length} decisions</p>
    <ul>{visible.map(([id, title, state]) => <li key={id}><a href={`#decision-${id}`}>{title} · {state}</a></li>)}</ul>
  </>
}
