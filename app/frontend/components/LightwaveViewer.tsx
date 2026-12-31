// app/frontend/components/LightwaveViewer.tsx
import { useEffect, useRef, useState } from "react"
import { AmbientLight, BoxHelper, BufferGeometry, Color, DirectionalLight, DoubleSide, Float32BufferAttribute, Mesh, MeshLambertMaterial, MeshNormalMaterial, PerspectiveCamera, Scene } from "three"
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js"
import { SVGRenderer } from "three/examples/jsm/renderers/SVGRenderer.js"

type Layer = { name: string, id: number, points: number[][], faces: number[][], surface_ids: number[] }
type Surface = { name: string, color: [number, number, number] }
export type LightwaveProps = { layers: Layer[], surfaces: Surface[] }

export default function LightwaveViewer({ layers, surfaces }: LightwaveProps) {
  const host = useRef<HTMLDivElement>(null)
  const [mode, setMode] = useState("Shaded")
  const [selected, select] = useState("all")
  const visible = layers.filter(layer => selected === "all" || selected === String(layer.id))
  useEffect(() => {
    const renderer = new SVGRenderer()
    renderer.setSize(640, 360)
    const svg = renderer.domElement
    svg.style.width = "100%"
    svg.style.height = "auto"
    host.current!.appendChild(svg)
    const camera = new PerspectiveCamera(38, 640 / 360, 0.1, 100)
    camera.position.set(3, 2, 5)
    const controls = new OrbitControls(camera, svg)
    controls.minDistance = 2
    controls.maxDistance = 16
    const scene = new Scene()
    scene.background = new Color(0x142037)
    const materials = surfaces.map(surface => mode === "Normals" ? new MeshNormalMaterial({ side: DoubleSide }) :
      new MeshLambertMaterial({ side: DoubleSide, color: new Color(...surface.color), wireframe: mode === "Wireframe" }))
    const resources = layers.map(layer => {
      const geometry = new BufferGeometry()
      geometry.setAttribute("position", new Float32BufferAttribute(layer.points.flatMap(([x, y, z]) => [x, y, -z]), 3))
      geometry.setIndex(layer.faces.flatMap(([a, b, c]) => [a, c, b]))
      layer.surface_ids.forEach((surface, index) => geometry.addGroup(3 * index, 3, surface))
      geometry.computeVertexNormals()
      const mesh = new Mesh(geometry, materials)
      mesh.visible = selected === "all" || selected === String(layer.id)
      const bounds = new BoxHelper(mesh, 0x48baca)
      bounds.visible = mesh.visible && mode === "Bounds"
      scene.add(mesh, bounds)
      return { geometry, bounds }
    })
    const sun = new DirectionalLight(0xffffff, 1.2)
    sun.position.set(2, 4, 3)
    scene.add(sun, new AmbientLight(0xffffff, 0.65))
    const draw = () => { renderer.render(scene, camera) }
    controls.addEventListener("change", draw)
    draw()
    return () => {
      controls.removeEventListener("change", draw)
      controls.dispose()
      resources.forEach(({ bounds, geometry }) => { bounds.dispose(); geometry.dispose() })
      materials.forEach(material => material.dispose())
      svg.remove()
    }
  }, [layers, surfaces, selected, mode])
  return <section data-testid="beacon" className="max-w-3xl overflow-hidden rounded-xl" style={{ background: "#142037", color: "#e4edf8" }}>
    <div className="flex flex-wrap items-center justify-between gap-2 p-4">
      <strong>Beacon · LWO2</strong>
      <span role="status">{visible.reduce((sum, layer) => sum + layer.faces.length, 0)} triangles · {visible.reduce((sum, layer) => sum + layer.points.length, 0)} points</span>
    </div>
    <div ref={host} role="img" aria-label={mode + " beacon"} />
    <div className="flex flex-wrap gap-4 px-4 py-2">
      {surfaces.map(surface => <span className="inline-flex items-center gap-2" key={surface.name}>
        <span className="inline-block h-3 w-3 rounded-full" style={{ backgroundColor: new Color(...surface.color).getStyle() }} />{surface.name}
      </span>)}
    </div>
    <div className="flex flex-wrap items-center gap-2 p-4">
      <select aria-label="Visible layer" value={selected} onChange={event => select(event.target.value)} style={{ color: "#142037", backgroundColor: "#fff" }}>
        <option value="all">All layers</option>
        {layers.map(layer => <option key={layer.id} value={layer.id}>{layer.name}</option>)}
      </select>
      {["Shaded", "Wireframe", "Normals", "Bounds"].map(label =>
        <button className="rounded border p-2" style={label === mode ? { background: "#8ee4db", color: "#142037" } : {}}
          key={label} aria-pressed={label === mode} onClick={() => setMode(label)}>{label}</button>
      )}
    </div>
  </section>
}
