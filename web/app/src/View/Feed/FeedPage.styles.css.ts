import { globalStyle, style } from "@vanilla-extract/css"
import { vars } from "@base/design-system/tokens"

export const page = style({ display: "grid", gap: vars.space.lg, padding: vars.space.lg, maxWidth: "72rem" })
export const header = style({ display: "flex", alignItems: "baseline", justifyContent: "space-between" })
export const title = style({
    margin: 0,
    fontSize: vars.fontSize.xl,
    fontWeight: 600,
    color: vars.color.textPrimary,
})
export const subtitle = style({ margin: 0, color: vars.color.textSecondary })
export const layout = style({
    display: "grid",
    gap: vars.space.lg,
    gridTemplateColumns: "minmax(0, 1fr)",
    "@media": { "screen and (min-width: 960px)": { gridTemplateColumns: "minmax(0, 1fr) 18rem" } },
    alignItems: "start",
})
export const feed = style({ display: "grid", gap: vars.space.md })
export const side = style({ display: "grid", gap: vars.space.md })
export const widget = style({
    display: "grid",
    gap: vars.space.sm,
    padding: vars.space.md,
    background: vars.color.surface,
    border: `1px solid ${vars.color.border}`,
    borderRadius: vars.radius.md,
})
export const widgetTitle = style({
    margin: 0,
    fontSize: vars.fontSize.md,
    fontWeight: 600,
    color: vars.color.textPrimary,
})
export const muted = style({ margin: 0, fontSize: vars.fontSize.sm, color: vars.color.textSecondary })
export const friendList = style({
    listStyle: "none",
    margin: 0,
    padding: 0,
    display: "grid",
    gap: vars.space.sm,
})
export const friend = style({
    display: "grid",
    gridTemplateColumns: "auto 1fr auto",
    alignItems: "center",
    gap: vars.space.sm,
})
export const avatar = style({
    display: "inline-grid",
    placeItems: "center",
    width: "2rem",
    height: "2rem",
    borderRadius: "999px",
    background: "#FC5200",
    color: "#fff",
    fontWeight: 700,
})
export const runCard = style({
    display: "grid",
    gridTemplateColumns: "minmax(0, 1fr)",
    overflow: "hidden",
    background: vars.color.surface,
    border: `1px solid ${vars.color.border}`,
    borderRadius: vars.radius.md,
    "@media": { "screen and (min-width: 720px)": { gridTemplateColumns: "320px minmax(0, 1fr)" } },
})
export const map = style({
    width: "100%",
    height: "100%",
    minHeight: "180px",
    background: "linear-gradient(135deg, #e8efe6 0%, #dde8ee 100%)",
    display: "block",
})
export const routeCasing = style({
    fill: "none",
    stroke: "#ffffff",
    strokeWidth: 7,
    strokeLinecap: "round",
    strokeLinejoin: "round",
})
export const route = style({
    fill: "none",
    stroke: "#FC5200",
    strokeWidth: 4,
    strokeLinecap: "round",
    strokeLinejoin: "round",
})
export const runBody = style({
    display: "grid",
    gap: vars.space.sm,
    padding: vars.space.md,
    alignContent: "start",
})
export const runHead = style({ display: "flex", gap: vars.space.sm, alignItems: "center" })
export const runner = style({ fontWeight: 600, color: vars.color.textPrimary })
export const runTitle = style({ margin: 0, fontSize: vars.fontSize.lg, color: vars.color.textPrimary })
export const stats = style({
    display: "grid",
    gridTemplateColumns: "repeat(3, 1fr)",
    gap: vars.space.sm,
    margin: 0,
})
globalStyle(`${stats} dt`, {
    fontSize: vars.fontSize.xs,
    color: vars.color.textSecondary,
    textTransform: "uppercase",
    letterSpacing: "0.05em",
})
globalStyle(`${stats} dd`, {
    margin: 0,
    fontSize: vars.fontSize.lg,
    fontWeight: 600,
    color: vars.color.textPrimary,
    fontVariantNumeric: "tabular-nums",
})
export const splits = style({
    listStyle: "none",
    margin: 0,
    padding: 0,
    display: "flex",
    flexWrap: "wrap",
    gap: vars.space.xs,
    fontSize: vars.fontSize.sm,
    fontVariantNumeric: "tabular-nums",
})
globalStyle(`${splits} li`, {
    display: "flex",
    gap: vars.space.xs,
    padding: `2px ${vars.space.sm}`,
    borderRadius: "999px",
    background: vars.color.muted,
    color: vars.color.textPrimary,
})
export const fastSplit = style({})
globalStyle(`${splits} li${fastSplit}`, { background: "#FC5200", color: "#fff" })
