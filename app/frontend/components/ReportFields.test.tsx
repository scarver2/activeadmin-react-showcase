// app/frontend/components/ReportFields.test.tsx
import { fireEvent, render, screen } from "@testing-library/react"
import ReportFields from "./ReportFields"

it("restores the native selections", () => {
  render(<><input id="field-plan" type="checkbox" /><ReportFields columns={["plan"]} selected={[]} pending={1} /></>)
  fireEvent.click(screen.getByText("Select all fields"))
  expect((screen.getByRole("checkbox") as HTMLInputElement).checked).toBe(true)
})
