// app/frontend/components/LightwaveViewer.tsx
import { useEffect, useRef, useState } from "react"
import { AmbientLight, BoxHelper, BufferGeometry, Color, DirectionalLight, Float32BufferAttribute, Mesh, MeshLambertMaterial, MeshNormalMaterial, PerspectiveCamera, Scene } from "three"
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js"
import { SVGRenderer } from "three/examples/jsm/renderers/SVGRenderer.js"

export type LightwaveProps = { points: number[][], faces: number[][] }

export default function LightwaveViewer({ points, faces }: LightwaveProps) {
  const host = useRef<HTMLDivElement>(null)
  const [mode, setMode] = useState("Shaded")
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
    const geometry = new BufferGeometry()
    geometry.setAttribute("position", new Float32BufferAttribute(points.flatMap(([x, y, z]) => [x, y, -z]), 3))
    geometry.setIndex(faces.flatMap(([a, b, c]) => [a, c, b]))
    geometry.computeVertexNormals()
    const material = mode === "Normals" ? new MeshNormalMaterial() :
      new MeshLambertMaterial({ color: 0xe99254, wireframe: mode === "Wireframe" })
    const mesh = new Mesh(geometry, material)
    const bounds = new BoxHelper(mesh, 0x48baca)
    bounds.visible = mode === "Bounds"
    const sun = new DirectionalLight(0xffffff, 2)
    sun.position.set(2, 4, 3)
    scene.add(mesh, bounds, sun, new AmbientLight(0xffffff, 0.45))
    const draw = () => { renderer.render(scene, camera) }
    controls.addEventListener("change", draw)
    draw()
    return () => {
      controls.removeEventListener("change", draw)
      controls.dispose()
      bounds.dispose()
      geometry.dispose()
      material.dispose()
      svg.remove()
    }
  }, [points, faces, mode])
  return <>
    <div ref={host} className="max-w-3xl rounded bg-slate-900" role="img" aria-label={mode + " beacon"} />
    <div className="flex flex-wrap gap-2">{["Shaded", "Wireframe", "Normals", "Bounds"].map(label =>
      <button className="rounded border p-3 aria-pressed:font-bold" key={label} aria-pressed={label === mode} onClick={() => setMode(label)}>{label}</button>
    )}</div>
  </>
}
