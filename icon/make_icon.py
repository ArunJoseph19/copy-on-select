"""Draw the app icon: a mouse pointer drag-selecting a Mobius strip. Writes icon.svg."""
import colorsys
import math
import pathlib

SIZE = 1024
CX, CY, SCALE = 462, 468, 216
R, HALF_WIDTH = 1.0, 0.44
SEGMENTS, BANDS = 180, 6
TILT = math.radians(62)
SPIN = math.radians(-18)
LIGHT = (-0.35, -0.55, 0.76)


def point(u, v):
    x = (R + v * math.cos(u / 2)) * math.cos(u)
    y = (R + v * math.cos(u / 2)) * math.sin(u)
    z = v * math.sin(u / 2)
    x, y = x * math.cos(SPIN) - y * math.sin(SPIN), x * math.sin(SPIN) + y * math.cos(SPIN)
    y, z = y * math.cos(TILT) - z * math.sin(TILT), y * math.sin(TILT) + z * math.cos(TILT)
    return x, y, z


def normal(a, b, c):
    ux, uy, uz = (b[i] - a[i] for i in range(3))
    vx, vy, vz = (c[i] - a[i] for i in range(3))
    n = (uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx)
    length = math.sqrt(sum(k * k for k in n)) or 1
    return tuple(k / length for k in n)


quads = []
for i in range(SEGMENTS):
    u0, u1 = 2 * math.pi * i / SEGMENTS, 2 * math.pi * (i + 1) / SEGMENTS
    for j in range(BANDS):
        v0 = -HALF_WIDTH + 2 * HALF_WIDTH * j / BANDS
        v1 = -HALF_WIDTH + 2 * HALF_WIDTH * (j + 1) / BANDS
        corners = [point(u0, v0), point(u1, v0), point(u1, v1), point(u0, v1)]
        n = normal(corners[0], corners[1], corners[3])
        lit = abs(sum(n[k] * LIGHT[k] for k in range(3)))
        # Cyan through blue to violet around the loop, so the single side reads as one band.
        hue = 0.50 + 0.26 * (0.5 - 0.5 * math.cos(u0))
        r, g, b = colorsys.hsv_to_rgb(hue, 0.80 - 0.38 * lit, 0.60 + 0.40 * lit)
        colour = f"#{int(r * 255):02x}{int(g * 255):02x}{int(b * 255):02x}"
        depth = sum(c[2] for c in corners) / 4
        path = " ".join(f"{CX + c[0] * SCALE:.1f},{CY + c[1] * SCALE:.1f}" for c in corners)
        quads.append((depth, path, colour))

quads.sort(key=lambda q: q[0])
strip = "\n".join(
    f'<polygon points="{p}" fill="{c}" stroke="{c}" stroke-width="1.2" stroke-linejoin="round"/>'
    for _, p, c in quads
)

SEL = (112, 246, 810, 690)  # left, top, right, bottom of the selection box
ARROW = [(0, 0), (0, 16.2), (4.4, 12.3), (7.3, 18.7), (10.0, 17.5), (7.2, 11.3), (12.7, 11.3)]
ARROW_SCALE = 12.4
arrow = " ".join(f"{SEL[2] + x * ARROW_SCALE:.1f},{SEL[3] + y * ARROW_SCALE:.1f}" for x, y in ARROW)

svg = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {SIZE} {SIZE}" width="{SIZE}" height="{SIZE}">
<defs>
  <filter id="soft" x="-20%" y="-20%" width="140%" height="140%">
    <feGaussianBlur stdDeviation="10"/>
  </filter>
</defs>
<rect width="{SIZE}" height="{SIZE}" fill="#ffffff"/>
<rect x="{SEL[0]}" y="{SEL[1]}" width="{SEL[2] - SEL[0]}" height="{SEL[3] - SEL[1]}" rx="12" fill="#2f7df6" fill-opacity="0.10"/>
{strip}
<rect x="{SEL[0]}" y="{SEL[1]}" width="{SEL[2] - SEL[0]}" height="{SEL[3] - SEL[1]}" rx="12" fill="none"
      stroke="#2f7df6" stroke-width="8" stroke-dasharray="28 18" stroke-linecap="round"/>
<polygon points="{arrow}" transform="translate(5 12)" fill="#1b2a4a" fill-opacity="0.28" filter="url(#soft)"/>
<polygon points="{arrow}" fill="#16181d" stroke="#ffffff" stroke-width="10" stroke-linejoin="round"/>
</svg>
"""
pathlib.Path(__file__).with_name("icon.svg").write_text(svg)
