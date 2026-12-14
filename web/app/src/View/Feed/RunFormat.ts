/** Formatting shared by the feed: pace as m:ss /km, durations, distances. */

export function formatPace(secondsPerKm: number | null | undefined): string {
    if (secondsPerKm == null || !Number.isFinite(secondsPerKm)) {
        return "–"
    }
    const total = Math.round(secondsPerKm)
    return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")} /km`
}

export function formatDuration(seconds: number): string {
    const total = Math.round(seconds)
    const h = Math.floor(total / 3600)
    const m = Math.floor((total % 3600) / 60)
    const s = total % 60
    return h > 0
        ? `${h}:${String(m).padStart(2, "0")}:${String(s).padStart(2, "0")}`
        : `${m}:${String(s).padStart(2, "0")}`
}

export function formatKm(meters: number): string {
    return `${(meters / 1000).toFixed(2)} km`
}

export function formatWhen(iso: string): string {
    const date = new Date(iso)
    return date.toLocaleString(undefined, {
        weekday: "short",
        hour: "numeric",
        minute: "2-digit",
        month: "short",
        day: "numeric",
    })
}

/** Projects a route onto a box and returns an SVG path, north up. */
export function routePath(
    points: { latitude: number; longitude: number }[],
    width: number,
    height: number,
    pad = 8,
): string {
    if (points.length < 2) {
        return ""
    }
    const midLat = points.reduce((sum, p) => sum + p.latitude, 0) / points.length
    const xScale = Math.cos((midLat * Math.PI) / 180)
    const xs = points.map((p) => p.longitude * xScale)
    const ys = points.map((p) => -p.latitude)
    const minX = Math.min(...xs)
    const maxX = Math.max(...xs)
    const minY = Math.min(...ys)
    const maxY = Math.max(...ys)
    const spanX = Math.max(maxX - minX, 1e-9)
    const spanY = Math.max(maxY - minY, 1e-9)
    const scale = Math.min((width - pad * 2) / spanX, (height - pad * 2) / spanY)
    const offsetX = (width - spanX * scale) / 2
    const offsetY = (height - spanY * scale) / 2
    return xs
        .map((x, i) => {
            const px = offsetX + (x - minX) * scale
            const py = offsetY + (ys[i]! - minY) * scale
            return `${i === 0 ? "M" : "L"}${px.toFixed(1)},${py.toFixed(1)}`
        })
        .join(" ")
}
