// app/frontend/components/LightwaveViewer.test.tsx
import { fireEvent, render, screen } from "@testing-library/react"
import LightwaveViewer from "./LightwaveViewer"

it("isolates geometry, renders each mode and releases the scene", () => {
  const layer = { name: "Cap", id: 0, points: [[0,0,0],[1,0,0],[0,1,0]], faces: [[0,2,1]], surface_ids: [0] }
  const view = render(<LightwaveViewer layers={[layer, { ...layer, name: "Base", id: 1 }]} surfaces={[{ name: "Copper", color: [1,0,0] }]} />)
  expect(screen.getByRole("status").textContent).toContain("2 triangles")
  fireEvent.change(screen.getByRole("combobox"), { target: { value: "1" } })
  expect(screen.getByRole("status").textContent).toContain("3 points")
  for (const button of screen.getAllByRole("button")) {
    fireEvent.click(button)
    expect(screen.getByRole("img").querySelector("svg path")).toBeTruthy()
  }
  view.unmount()
})
