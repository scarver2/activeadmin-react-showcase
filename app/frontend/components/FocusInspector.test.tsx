// app/frontend/components/FocusInspector.test.tsx
import { act, fireEvent, render, screen } from "@testing-library/react"
import FocusInspector from "./FocusInspector"

it("reports focused roles and preferences without copying field values", () => {
  vi.stubGlobal("matchMedia", (query: string) => ({ matches: query.includes("reduce") }))
  try {
    render(<><FocusInspector /><input role="combobox" defaultValue="private" /></>)
    const toggle = screen.getByRole("button")
    fireEvent.click(toggle)
    const input = screen.getByRole("combobox")
    act(() => input.focus())
    expect(screen.getByTestId("focus-readout")).toHaveTextContent("combobox")
    expect(screen.getByTestId("focus-readout")).toHaveTextContent("reduced-motion")
    expect(screen.getByTestId("focus-readout")).not.toHaveTextContent("private")
    fireEvent.click(toggle)
    expect(screen.queryByTestId("focus-readout")).toBeNull()
  } finally {
    vi.unstubAllGlobals()
  }
})
