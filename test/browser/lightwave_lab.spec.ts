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
      await expect(page.getByText(/Halo · 32 triangles|Halo · 32 points/)).toBeVisible()
      if (!javaScriptEnabled) {
        await expect(page.getByText(/See the numerical mesh/)).toBeVisible()
        await page.getByText("Numerical mesh and materials", { exact: true }).click()
        await expect(page.locator("pre").filter({ hasText: "surface_ids" })).toContainText("Enamel")
        return
      }
      const viewer = page.getByTestId("beacon")
      const svg = viewer.locator("svg")
      const projection = () => svg.locator("path").evaluateAll(paths => paths.map(path => path.getAttribute("d")).join(" "))
      await expect(viewer.getByRole("status")).toContainText("40 triangles")
      await viewer.evaluate(node => node.scrollIntoView({ block: "center" }))
      await svg.hover()
      for (const button of ["left", "right"] as const) {
        const box = (await svg.boundingBox())!
        const x = box.x + box.width / 2
        const y = box.y + box.height / 2
        const before = await projection()
        await page.mouse.move(x, y)
        await page.mouse.down({ button })
        await page.mouse.move(x + 65, y + 18, { steps: 5 })
        await page.mouse.up({ button })
        await expect.poll(projection).not.toEqual(before)
      }
      const beforeZoom = await projection()
      await page.mouse.wheel(0, -125)
      await expect.poll(projection).not.toEqual(beforeZoom)
      const select = viewer.getByLabel("Visible layer")
      await select.selectOption("1")
      await expect(viewer.getByRole("status")).toContainText("32 triangles")
      await select.selectOption("0")
      await expect(viewer.getByRole("status")).toContainText("8 triangles")
      await select.selectOption("all")
      for (const [width, modes] of [[1280, ["Shaded", "Wireframe", "Normals", "Bounds"]], [390, ["Shaded"]]] as const) {
        await page.setViewportSize({ width, height: 900 })
        for (const mode of modes) {
          await viewer.getByRole("button", { name: mode, exact: true }).click()
          await expect(viewer.getByRole("img", { name: mode + " beacon" }).locator("svg path").first()).toBeAttached()
          await expect.poll(() => page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true)
          if (process.env.CAPTURE_LAB) {
            await page.evaluate(async () => {
              await new Promise<void>(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve())))
              await Promise.all(document.getAnimations().filter(a => a.effect?.getTiming().iterations === 1).map(a => a.finished.catch(() => {})))
            })
            await viewer.evaluate(node => node.scrollIntoView({ block: "center" }))
            await viewer.screenshot({ path: `docs/screenshots/lightwave-${mode.toLowerCase()}-${width}.png` })
          }
        }
      }
    })
  })
}
