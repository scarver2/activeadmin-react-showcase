// app/frontend/components/LightwaveViewer.test.tsx
import { fireEvent, render, screen } from "@testing-library/react"
import LightwaveViewer from "./LightwaveViewer"

it("renders each mode and releases the scene", () => {
  const view = render(<LightwaveViewer points={[[0,0,0],[1,0,0],[0,1,0]]} faces={[[0,2,1]]} />)
  for (const button of screen.getAllByRole("button")) {
    fireEvent.click(button)
    expect(screen.getByRole("img").querySelector("svg")).toBeTruthy()
  }
  view.unmount()
})
