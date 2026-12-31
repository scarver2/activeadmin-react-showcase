// test/browser/accessibility_lab.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`accessibility_lab JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("checks keyboard focus, validation and media preferences", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/accessibility_lab")
      if (!javaScriptEnabled) await expect(page.getByText("Use Tab and Shift", { exact: false })).toHaveCount(1)
      await page.emulateMedia({ forcedColors: "active", reducedMotion: "reduce" })
      if (javaScriptEnabled) {
        const toggle = page.getByRole("button", { name: "Inspect keyboard focus" })
        await toggle.press("Enter")
        await expect(page.getByTestId("focus-readout")).toContainText("forced-colors")
        await expect(page.getByTestId("focus-readout")).toContainText("reduced-motion")
        await page.keyboard.press("Control+k")
        await expect(page.getByRole("dialog").getByRole("combobox")).toBeFocused()
        await expect(page.getByTestId("focus-readout")).toContainText("combobox")
        await page.keyboard.press("Escape")
        await expect(page.getByRole("button", { name: /Search Showcase/ })).toBeFocused()
      }
      await page.getByText("Keyboard exercise").press("Space")
      await expect(page.getByText(/Toggle this disclosure/)).toBeHidden()
      const check = page.getByRole("button", { name: "Check example" })
      expect((await check.boundingBox())!.height).toBeGreaterThanOrEqual(44)
      await check.press("Enter")
      const field = page.getByRole("textbox", { name: "Example name" })
      await expect(field).toHaveAccessibleDescription("Enter a sample name before continuing.")
      await field.fill("Example")
      await field.press("Enter")
      await expect(page.getByText("Example accepted.")).toBeVisible()
    })
  })
}
