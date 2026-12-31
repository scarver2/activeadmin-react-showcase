// test/browser/permissions_lab.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`permissions_lab JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("rejects a stale editor form after switching roles in another tab", async ({ page, context }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/permissions_lab")
      await page.getByRole("button", { name: "Switch to editor" }).press("Enter")
      await page.getByRole("button", { name: "Create sample workspace" }).press("Enter")
      const favorite = page.getByRole("button", { name: "Add to favorites" }).first()
      await expect(favorite).toBeVisible()
      if (process.env.CAPTURE_LAB && javaScriptEnabled) await page.screenshot({ fullPage: true, path: "docs/screenshots/permissions-editor.png" })
      const other = await context.newPage()
      await other.goto("/admin/permissions_lab")
      await other.getByRole("button", { name: "Switch to observer" }).press("Enter")
      await expect(other.getByRole("heading", { name: "Acting as observer" })).toBeVisible()
      await expect(other.getByRole("button", { name: "Add to favorites" })).toHaveCount(0)
      if (process.env.CAPTURE_LAB && javaScriptEnabled) await other.screenshot({ fullPage: true, path: "docs/screenshots/permissions-observer.png" })
      const denied = page.waitForResponse(r => r.url().endsWith("/permissions_lab/favorite"))
      await favorite.press("Enter")
      expect((await denied).status()).toBe(403)
    })
  })
}
