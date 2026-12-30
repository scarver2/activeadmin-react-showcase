// test/browser/theme_integration.spec.ts

import { expect, test } from "@playwright/test"

async function signIn(page: import("@playwright/test").Page) {
  await page.goto("/admin/login")
  await page.getByLabel("Email").fill("admin@example.test")
  await page.getByLabel("Password").fill("showcase-password")
  await page.getByRole("button", { name: "Sign In" }).click()
  await expect(page).toHaveURL(/\/admin(?:\/)?$/)
}

test("applies the V3 recipe to native ActiveAdmin and React-island surfaces", async ({ page }) => {
  await signIn(page)

  await expect(page.getByRole("heading", { name: "See the operation." })).toBeVisible()
  await page.goto("/admin/accounts")
  const tokens = await page.locator("body").evaluate((body) => {
    const styles = getComputedStyle(body)
    return {
      background: styles.getPropertyValue("--aat-background").trim(),
      border: styles.getPropertyValue("--aat-border").trim(),
      focus: styles.getPropertyValue("--aat-focus").trim(),
      surface: styles.getPropertyValue("--aat-surface").trim()
    }
  })
  expect(tokens).toEqual({ background: "#f3f4f5", border: "#87929c", focus: "#175eac", surface: "#fff" })

  await expect(page.locator("table.data-table")).toBeVisible()
  await page.goto("/admin/admin_users/new")
  const email = page.getByLabel("Email")
  await email.focus()
  await expect(email).toBeFocused()
  expect(await email.evaluate((element) => getComputedStyle(element).outlineStyle)).not.toBe("none")

  await page.goto("/admin/data_explorer")
  await expect(page.getByTestId("account-explorer-results")).toContainText("6 accounts")
  if (process.env.CAPTURE_SHOWCASE_SCREENSHOTS) {
    await page.screenshot({ fullPage: true, path: "docs/screenshots/activeadmin-v3-theme.png" })
  }
})

test("keeps the themed server fallback useful without JavaScript", async ({ browser }) => {
  const context = await browser.newContext({ javaScriptEnabled: false })
  const page = await context.newPage()
  await signIn(page)
  await page.goto("/admin/data_explorer")

  await expect(page.getByText(/Accounts available without JavaScript/)).toBeVisible()
  await expect(page.getByRole("link", { name: "Browse Rails-owned Accounts" })).toBeVisible()
  expect(await page.locator("body").evaluate((body) => getComputedStyle(body).getPropertyValue("--aat-surface").trim()))
    .toBe("#fff")

  await context.close()
})

test("keeps V3 account rows inside the page in both palettes", async ({ page }) => {
  await signIn(page)
  await page.goto("/admin/accounts")
  for (const palette of ["light", "dark"]) {
    const dark = palette === "dark"
    if (await page.locator("html.dark").count() !== Number(dark)) {
      await page.getByRole("button", { name: "Toggle dark mode" }).click()
    }
    await expect(page.locator("html.dark")).toHaveCount(Number(dark))
    for (const width of [1440, 390]) {
      await page.setViewportSize({ width, height: 1000 })
      await expect(page.locator("table.data-table")).toBeVisible()
      expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true)
      if (process.env.CAPTURE_SHOWCASE_SCREENSHOTS) {
        await page.screenshot({ fullPage: true, path: `docs/screenshots/v3-accounts-${width}-${palette}.png` })
      }
    }
  }
})
