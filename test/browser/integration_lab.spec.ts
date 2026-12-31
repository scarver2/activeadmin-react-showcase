// test/browser/integration_lab.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`integration_lab JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("honors the provider retry window and restores a receipt on reload", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/integration_lab")
      await page.getByLabel("Provider response").selectOption("rate_limit")
      await page.getByRole("button", { name: "Run simulation" }).click()
      await expect(page.getByText(/Retry-After 30s/)).toBeVisible()
      await page.getByRole("button", { name: "Advance clock to 30s" }).press("Enter")
      await page.getByRole("button", { name: "Retry delivery" }).press("Enter")
      await expect(page.getByText(/Applied webhook 1/)).toBeVisible()
      await page.reload()
      await expect(page.getByText(/Applied webhook 1/)).toHaveCount(1)
      await expect(page.getByRole("button", { name: "Retry delivery" })).toHaveCount(0)
    })
  })
}
