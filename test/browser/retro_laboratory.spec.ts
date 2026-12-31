// test/browser/retro_laboratory.spec.ts
import { expect, test } from "@playwright/test"

for (const key of ["c64_geos", "atari_st"]) {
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
        const breadcrumb = page.getByRole("navigation", { name: "breadcrumb", exact: true })
        await expect(breadcrumb).toBeVisible()
        await expect.poll(async () => {
          const header = await page.locator(".showcase-top-shell").boundingBox()
          const links = await breadcrumb.boundingBox()
          return header && links && links.y >= header.y + header.height
        }).toBe(true)
        const footer = study.locator("footer")
        await expect(footer).toHaveCSS("border-block-start-width", "1px")
        await expect(footer).toHaveCSS("border-block-start-style", "solid")
        await expect(footer).toHaveCSS("border-block-end-width", "0px")
        if (process.env.CAPTURE_SHOWCASE_SCREENSHOTS) {
          await page.screenshot({ fullPage: true, path: `docs/screenshots/${key}-${width}-${mode}.png` })
        }
        const count = await study.locator("tbody tr").count()
        await study.getByLabel("Account status").selectOption("trial")
        const apply = study.getByRole("button", { name: "Apply" })
        await study.getByLabel("Account status").press("Tab")
        await expect(apply).toBeFocused()
        await expect(apply).toHaveCSS("outline-style", "solid")
        await apply.press("Enter")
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

for (const key of ["c64_geos", "atari_st"]) {
  test(`${key} honors user preferences and keeps narrow scrolling local`, async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 1000 })
    await page.emulateMedia({ reducedMotion: "reduce", forcedColors: "active" })
    await page.goto("/admin/login")
    await page.getByLabel("Email").fill("admin@example.test")
    await page.getByLabel("Password").fill("showcase-password")
    await page.getByRole("button", { name: "Sign In" }).click()
    await expect(page).toHaveURL(/\/admin$/)
    await page.goto(`/admin/${key}_laboratory`)
    const region = page.getByRole("region", { name: "Account records" })
    await expect(region).toHaveCSS("transition-duration", "0s")
    await expect(region).toHaveCSS("animation-name", "none")
    await region.focus()
    await expect(region).toBeFocused()
    await expect(region).toHaveCSS("outline-style", "solid")
    await page.keyboard.press("ArrowRight")
    await expect.poll(() => region.evaluate(element => element.scrollLeft)).toBeGreaterThan(0)
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true)
  })
}
