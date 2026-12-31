// app/frontend/components/DecisionIndex.test.tsx
import { fireEvent, render, screen } from "@testing-library/react"
import DecisionIndex from "./DecisionIndex"

it("filters evidence by component", () => {
  render(<DecisionIndex rows={[[1, "Queue", "accepted", "worker"], [2, "Web", "proposed", "app"]]} />)
  fireEvent.change(screen.getByRole("searchbox"), { target: { value: "WORK" } })
  expect(screen.getByRole("link").getAttribute("href")).toBe("#decision-1")
})
