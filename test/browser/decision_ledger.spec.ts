// test/browser/decision_ledger.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`decision_ledger JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("requires explicit acceptance", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/decision_ledger")
      if (!javaScriptEnabled) await expect(page.getByText("Browse the complete record below", { exact: false })).toHaveCount(1)
      const title = "Use queues " + Date.now()
      for (const field of ["Title", "Context", "Direction", "Alternatives", "Consequences", "Invariants", "Evidence", "Implementation", "Tests", "Documentation"]) {
        await page.getByLabel(field, { exact: true }).fill(field === "Title" ? title : "Example")
      }
      await page.getByRole("button", { name: "Record proposal" }).click()
      const record = page.locator("article").filter({ hasText: title })
      await record.getByText("Accept decision").click()
      await expect(record).toContainText("accepted")
      if (javaScriptEnabled) await page.getByLabel("Find a decision").fill(title)
    })
  })
}
