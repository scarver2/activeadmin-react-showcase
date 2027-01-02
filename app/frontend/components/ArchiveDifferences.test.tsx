// app/frontend/components/ArchiveDifferences.test.tsx
import { fireEvent, render, screen } from "@testing-library/react"
import ArchiveDifferences from "./ArchiveDifferences"

it("finds contacts losing a single or shared field and resets the summary", () => {
  render(<ArchiveDifferences entries={[
    { name: "Avery", omitted: ["Nickname", "Phones"] },
    { name: "Jordan", omitted: ["Phones"] }
  ]} />)
  const select = screen.getByLabelText("Find an omitted field")
  const status = screen.getByRole("status")
  expect(status.textContent).toBe("2 source-only fields")
  fireEvent.change(select, { target: { value: "Nickname" } })
  expect(status.textContent).toBe("Avery")
  fireEvent.change(select, { target: { value: "Phones" } })
  expect(status.textContent).toBe("Avery, Jordan")
  fireEvent.change(select, { target: { value: "" } })
  expect(status.textContent).toBe("2 source-only fields")
})
