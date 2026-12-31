// test/browser/lightwave_lab.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`lightwave_lab JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("traces the beacon geometry and changes inspection modes", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/lightwave_lab")
      await expect(page.getByText(/Unknown chunks skipped/)).toContainText("DEMO")
      if (javaScriptEnabled) {
        for (const mode of ["Shaded", "Wireframe", "Normals", "Bounds"]) {
          await page.getByRole("button", { name: mode, exact: true }).click()
          await expect(page.getByRole("img", { name: mode + " beacon" }).locator("svg path").first()).toBeAttached()
          if (mode === "Shaded" && process.env.CAPTURE_LAB) {
            const beacon = page.getByRole("img", { name: "Shaded beacon" })
            await beacon.evaluate(node => node.scrollIntoView({ block: "center" }))
            await beacon.screenshot({ path: "tmp/beacon.png" })
          }
        }
      } else await expect(page.getByText(/numerical mesh/)).toBeVisible()
    })
  })
}
