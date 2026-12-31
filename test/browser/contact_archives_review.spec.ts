// test/browser/contact_archives_review.spec.ts
import { expect, test } from "@playwright/test"

for (const javaScriptEnabled of [true, false]) {
  test.describe(`contact_archives JS=${javaScriptEnabled}`, () => {
    test.use({ javaScriptEnabled })
    test("verifies a synthetic bundle and reviews a merge", async ({ page }) => {
      await page.goto("/admin/login")
      await page.getByLabel("Email").fill("admin@example.test")
      await page.getByLabel("Password").fill("showcase-password")
      await page.getByRole("button", { name: "Sign In" }).click()
      await expect(page).toHaveURL(/\/admin$/)
      await page.goto("/admin/contact_archives")
      await page.getByLabel("Northstar files").setInputFiles(["avery", "avery-alternate", "jordan"].map(name => "data/contact_archives/Northstar.abbu/" + name + ".abcdp"))
      await page.getByText("Verify bundle").click()
      await page.getByLabel("Avery profile").selectOption("Morgan")
      await page.getByLabel("Avery title").selectOption("Operations Lead")
      await page.getByText("Preview selection").click()
      await expect(page.getByText("Canonical preview")).toBeVisible()
      await page.getByLabel("Destination account").selectOption({ index: 1 })
      if (javaScriptEnabled) {
        const review = page.getByTestId("archive-review")
        for (const width of [1280, 390]) {
          await page.setViewportSize({ width, height: width === 390 ? 844 : 900 })
          await expect.poll(() => page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true)
          await expect(review.getByText("Selected JSON")).toBeVisible()
          if (process.env.CAPTURE_LAB) {
            await page.setViewportSize({ width, height: 1600 })
            await page.evaluate(async () => {
              await new Promise<void>(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve())))
              await Promise.all(document.getAnimations().filter(a => a.effect?.getTiming().iterations === 1).map(a => a.finished.catch(() => {})))
            })
            await review.evaluate(node => node.scrollIntoView({ block: "center" }))
            await review.screenshot({ path: `docs/screenshots/archive-review-${width}.png` })
          }
        }
      }
      await page.getByText("Import selection").click()
      await expect(page.getByText("Selection imported.")).toBeVisible()
    })
  })
}
