#!/usr/bin/env python3
"""Full-size paper template of the V2 wooden front: 4 A4 portrait pages (10 mm overlap), from the checked laser file.
Hold the real knobs, meter, plaque, louvre and escutcheon against it; check the 100 mm bar first (printer scaling OFF / 100%)."""
import os, re, subprocess, tempfile, xml.etree.ElementTree as ET
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cut", "V2_1_front_A3.svg")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cut", "V2_front_paper_template_4xA4.pdf")
paths = "".join(f'<path d="{e.get("d")}"/>' for e in ET.parse(SRC).getroot().iter() if e.tag.endswith("path"))
# the source is in sheet mm with y running -420..0 (viewBox 0 -420 297 420)
tiles = [("1 of 4: TOP LEFT", 0, 148.5, 0, 210), ("2 of 4: TOP RIGHT", 148.5, 297, 0, 210),
         ("3 of 4: BOTTOM LEFT", 0, 148.5, 210, 420), ("4 of 4: BOTTOM RIGHT", 148.5, 297, 210, 420)]
OV = 10; M = 12
pdfs = []
with tempfile.TemporaryDirectory() as d:
    for i, (lab, x0, x1, y0, y1) in enumerate(tiles):
        X0, X1, Y0, Y1 = x0 - OV, x1 + OV, y0 - OV, y1 + OV          # with the overlap (sheet coords, y down from the top)
        tx, ty = M - X0, M + 8 - Y0
        bar = ('<g stroke="#000" stroke-width="0.3"><line x1="12" y1="282" x2="112" y2="282"/><line x1="12" y1="279" x2="12" y2="285"/>'
               '<line x1="112" y1="279" x2="112" y2="285"/></g><text x="12" y="290" font-size="4" font-family="sans-serif">'
               'MEASURE: this bar must be exactly 100 mm (print at 100 %, no "fit to page")</text>') if i == 0 else ""
        svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="210mm" height="297mm" viewBox="0 0 210 297">
<defs><clipPath id="c"><rect x="{M}" y="{M + 8}" width="{X1 - X0}" height="{Y1 - Y0}"/></clipPath></defs>
<text x="{M}" y="{M + 4}" font-size="5" font-family="sans-serif">V2 front, FULL SIZE, page {lab}. Tape: dashed lines on top of each other.</text>
<g clip-path="url(#c)"><g transform="translate({tx},{ty + 420})" fill="none" stroke="#000" stroke-width="0.3">{paths}</g></g>
<rect x="{M}" y="{M + 8}" width="{X1 - X0}" height="{Y1 - Y0}" fill="none" stroke="#999" stroke-width="0.2"/>
<g stroke="#555" stroke-width="0.25" stroke-dasharray="3,2">
 <line x1="{M + (x0 - X0) if x0 > 0 else -99}" y1="{M + 8}" x2="{M + (x0 - X0) if x0 > 0 else -99}" y2="{M + 8 + Y1 - Y0}"/>
 <line x1="{M + (x1 - X0) if x1 < 297 else -99}" y1="{M + 8}" x2="{M + (x1 - X0) if x1 < 297 else -99}" y2="{M + 8 + Y1 - Y0}"/>
 <line x1="{M}" y1="{M + 8 + (y0 - Y0) if y0 > 0 else -99}" x2="{M + X1 - X0}" y2="{M + 8 + (y0 - Y0) if y0 > 0 else -99}"/>
 <line x1="{M}" y1="{M + 8 + (y1 - Y0) if y1 < 420 else -99}" x2="{M + X1 - X0}" y2="{M + 8 + (y1 - Y0) if y1 < 420 else -99}"/>
</g>{bar}
</svg>'''
        open(f"{d}/p{i}.svg", "w").write(svg)
        subprocess.run(["rsvg-convert", "-f", "pdf", "-o", f"{d}/p{i}.pdf", f"{d}/p{i}.svg"], check=True)
        pdfs.append(f"{d}/p{i}.pdf")
    subprocess.run(["pdfunite", *pdfs, OUT], check=True)
print("wrote", OUT)
