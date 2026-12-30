// test/browser/macintosh_laboratory.spec.ts
import { expect, test } from "@playwright/test"

for (const key of ["macintosh_mono", "macintosh_color"]) {
  for (const width of [1440, 390]) {
    for (const javaScriptEnabled of [true, false]) {
      const mode = javaScriptEnabled ? "js" : "no-js"
      test(`${key} at ${width}px with ${mode}`, async ({ browser }) => {
        const context = await browser.newContext({ javaScriptEnabled, viewport: { width, height: 1000 } })
        const page = await context.newPage()
        await page.goto("/admin/login")
        await page.getByLabel("Email").fill("admin@example.test")
        await page.getByLabel("Password").fill("showcase-password")
        await page.getByRole("button", { name: "Sign In" }).click()
        await expect(page).toHaveURL(/\/admin$/)
        await page.goto(`/admin/${key}_laboratory`)
        await expect(page.locator("body")).toHaveAttribute("data-activeadmin-theme", key)
        const study = page.locator(`.${key.replace("_", "-")}-workspace`)
        await expect(study).toBeVisible()
        await expect(study).toHaveCSS("color-scheme", "light")
        await expect(study.getByRole("region", { name: "Account records" })).toHaveCSS("overflow-x", "auto")
        expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true)
        const footer = study.locator("footer")
        await expect(footer).toHaveCSS("border-block-start-width", "1px")
        await expect(footer).toHaveCSS("border-block-start-style", "solid")
        await expect(footer).toHaveCSS("border-block-end-width", "0px")
        if (process.env.CAPTURE_SHOWCASE_SCREENSHOTS) {
          await page.screenshot({ fullPage: true, path: `docs/screenshots/${key}-${width}-${mode}.png` })
        }
        const count = await study.locator("tbody tr").count()
        await study.getByLabel("Account status").selectOption("trial")
        await study.getByRole("button", { name: "Apply" }).press("Enter")
        await expect(page).toHaveURL(/status=trial/)
        const tags = study.locator("tbody td:last-child span")
        await expect(tags).not.toHaveCount(0)
        expect((await tags.allTextContents()).every(tag => tag === "trial")).toBe(true)
        await study.getByRole("link", { name: "Reset", exact: true }).click()
        await expect(study.locator("tbody tr")).toHaveCount(count)
        await context.close()
      })
    }
  }
}
