// test/browser/report_workbench.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`report_workbench JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("previews and downloads an authorized background report", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/report_workbench")
      if (!javaScriptEnabled) await expect(page.getByText("Choose fields below", { exact: false })).toHaveCount(1)
      await page.getByLabel("Plan", { exact: true }).uncheck()
      await page.getByText("Preview rows").click()
      await expect(page.getByRole("columnheader", { name: "Plan" })).toHaveCount(0)
      const previous = await page.getByRole("link", { name: /Download CSV/ }).count()
      await page.getByText("Export previewed columns").click()
      await expect.poll(async () => {
        await page.getByText("Refresh progress").click()
        return page.getByRole("link", { name: /Download CSV/ }).count()
      }, { timeout: 20000 }).toBeGreaterThan(previous)
      const download = page.waitForEvent("download")
      await page.getByRole("link", { name: /Download CSV/ }).first().click()
      expect((await download).suggestedFilename()).toBe("accounts.csv")
    })
  })
}
