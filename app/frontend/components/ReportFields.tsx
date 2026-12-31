// app/frontend/components/ReportFields.tsx
import { useState } from "react"

export default function ReportFields({ columns, selected, pending }: { columns: string[], selected: string[], pending: number }) {
  const [count, setCount] = useState(selected.length)
  function selectAll() {
    columns.forEach(name => {
      const input = document.getElementById("field-" + name) as HTMLInputElement
      input.checked = true
    })
    setCount(columns.length)
  }
  return <div className="flex items-center gap-4">
    <button type="button" className="rounded border p-2" onClick={selectAll}>Select all fields</button>
    <span role="status">{pending} in progress · {count} fields at last preview or selection reset</span>
  </div>
}
