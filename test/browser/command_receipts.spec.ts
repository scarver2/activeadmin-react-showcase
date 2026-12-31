// test/browser/command_receipts.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`Command receipt JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("recovers progress by URL without a live connection", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/command_palette")
      if (javaScriptEnabled) {
        await page.keyboard.press("Control+k")
        const query = page.getByRole("combobox", { name: "Search pages, accounts and articles" })
        await query.fill("Run account summary")
        await page.getByRole("dialog").getByRole("button", { name: "Search", exact: true }).click()
        await expect(page.getByRole("option").filter({ hasText: "Run account summary" })).toBeVisible()
        await query.press("Enter")
        await page.routeWebSocket("**/cable*", socket => socket.close())
      } else {
        await page.getByRole("link", { name: "Run account summary demo", exact: true }).press("Enter")
      }
      await page.getByRole("button", { name: "Confirm command" }).press("Enter")
      await expect(page).toHaveURL(/live_jobs\?operation_id=/)
      const receipt = page.url()
      await expect(page.getByText("Command receipt", { exact: true })).toBeVisible()
      await expect(async () => {
        await page.goto(receipt)
        await expect(page.getByText("Snapshot · completed · 100%")).toBeVisible({ timeout: 600 })
      }).toPass({ timeout: 18000 })
      await page.getByRole("link", { name: "Review retry" }).press("Enter")
      await page.getByRole("button", { name: "Confirm command" }).press("Enter")
      await expect(page.getByRole("link", { name: "Previous receipt" })).toBeVisible()
      expect(page.url()).not.toBe(receipt)
    })
  })
}
