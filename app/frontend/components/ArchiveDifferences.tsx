// app/frontend/components/ArchiveDifferences.tsx
import { useState } from "react"

type Entry = { name: string, omitted: string[] }

export default function ArchiveDifferences({ entries }: { entries: Entry[] }) {
  const [field, setField] = useState("")
  const fields = [...new Set(entries.flatMap(entry => entry.omitted))].sort()
  const matches = entries.filter(entry => entry.omitted.includes(field))

  return <div className="mb-4 flex flex-wrap items-center gap-3">
    <label>Find an omitted field
      <select className="ml-2 max-w-full" value={field} onChange={event => setField(event.target.value)}>
        <option value="">Select a field</option>
        {fields.map(name => <option key={name}>{name}</option>)}
      </select>
    </label>
    <span role="status" aria-label="Affected contacts">{field ? matches.map(entry => entry.name).join(", ") : `${fields.length} source-only fields`}</span>
  </div>
}
