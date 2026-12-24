#!/usr/bin/env python3
"""Independent reference renderer and geometry tests (no MCU execution)."""
import math
import re
import struct
import unittest
from pathlib import Path

COLORS = dict(red=0xf800, green=0x07e0, blue=0x001f, black=0,
              white=0xffff, yellow=0xffe0, cyan=0x07ff, magenta=0xf81f)
SCHEMAS = dict(pixel="xy", line="xyxy", rect="xyxy", fillrect="xyxy",
               square="xys", fillsquare="xys", circle="xyr", fillcircle="xyr",
               triangle="xyxyxy", filltriangle="xyxyxy", text="xyzt")
LIMITS = dict(x=800, y=480, r=800, s=800, z=16)
FONT = Path(__file__).resolve().parents[1] / "include/font5x7.inc"
GLYPHS = [
    tuple(int(v, 16) for v in re.findall(r"0x[0-9a-f]{2}", line.split("@")[0]))
    for line in FONT.read_text().splitlines() if ".byte" in line
]

def parse(command):
    if command == "clear":
        return "clear", 0, ()
    if len(command) > 95 or not all(32 <= ord(c) <= 126 for c in command):
        raise ValueError(command)
    name, sep, args = command.partition(" ")
    if not sep or name not in SCHEMAS:
        raise ValueError(command)
    schema = SCHEMAS[name]
    fields = args.split(",", len(schema))
    if len(fields) != len(schema) + 1 or fields[0] not in COLORS:
        raise ValueError(command)
    values = []
    for kind, field in zip(schema, fields[1:]):
        if kind == "t":
            if not field:
                raise ValueError(command)
            values.append(field)
            continue
        if not re.fullmatch(r"[0-9]+", field):
            raise ValueError(command)
        value = int(field)
        limit = LIMITS[kind]
        if value > limit or (kind in "sz" and value == 0):
            raise ValueError(command)
        values.append(min(value, limit-1) if kind in "xy" else value)
    return name, COLORS[fields[0]], tuple(values)

def pixels(a, b):
    (x, y), (x1, y1) = sorted((a, b))
    dx, dy = x1-x, -abs(y1-y)
    sy = 1 if y1 >= y else -1
    err = dx + dy
    while True:
        yield x, y
        if (x, y) == (x1, y1):
            return
        e2 = 2*err
        if e2 >= dy:
            err += dy
            x += 1
        if e2 <= dx:
            err += dx
            y += sy

def box(x0,y0,x1,y1):
    a,b = sorted((x0,x1))
    c,d = sorted((y0,y1))
    return {(x,y) for x in range(max(a,0),min(b,799)+1)
            for y in range(max(c,0),min(d,479)+1)}

def outline(x0,y0,x1,y1):
    return (box(x0,y0,x1,y0) | box(x0,y1,x1,y1)
            | box(x0,y0,x0,y1) | box(x1,y0,x1,y1))

def circle(cx,cy,r):
    x,y,p = r,0,1-r
    out = set()
    while x >= y:
        for a,b in ((x,y),(y,x)):
            for sx in (-1,1):
                for sy in (-1,1):
                    out.add((cx+sx*a,cy+sy*b))
        y += 1
        if p >= 0:
            x -= 1
            p += 2*(y-x)+1
        else:
            p += 2*y+1
    return out

def disk(cx,cy,r):
    out = set()
    for x in range(max(0,cx-r),min(799,cx+r)+1):
        half = math.isqrt(r*r-(x-cx)**2)
        out.update((x,y) for y in range(max(0,cy-half),min(479,cy+half)+1))
    return out

def edge(a,b,p):
    return (b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])

def triangle(a,b,c,filled):
    borders = set(pixels(a,b)) | set(pixels(b,c)) | set(pixels(c,a))
    winding = edge(a,b,c)
    if not filled or not winding:
        return borders
    return {(x,y) for x in range(min(a[0],b[0],c[0]),max(a[0],b[0],c[0])+1)
            for y in range(min(a[1],b[1],c[1]),max(a[1],b[1],c[1])+1)
            if all(edge(v,w,(x,y))*winding >= 0 for v,w in ((a,b),(b,c),(c,a)))}

def glyph_text(x,y,scale,message):
    out = set()
    for i,c in enumerate(message):
        for row,bits in enumerate(GLYPHS[ord(c)-32]):
            for col in range(5):
                if bits & (16>>col):
                    px,py=x+(i*6+col)*scale,y+row*scale
                    out.update(box(px,py,px+scale-1,py+scale-1))
    return out

def points(name,v):
    if name == "pixel":
        p = {v}
    elif name == "line":
        p = set(pixels(v[:2],v[2:]))
    elif name in ("rect","fillrect"):
        p = (box if name.startswith("fill") else outline)(*v)
    elif name in ("square","fillsquare"):
        x,y,s = v
        p = (box if name.startswith("fill") else outline)(x,y,x+s-1,y+s-1)
    elif name in ("circle","fillcircle"):
        p = (disk if name.startswith("fill") else circle)(*v)
    elif name in ("triangle","filltriangle"):
        p = triangle(v[:2],v[2:4],v[4:],name.startswith("fill"))
    elif name == "text":
        p = glyph_text(*v)
    else:
        raise ValueError(name)
    return {(x,y) for x,y in p if 0 <= x < 800 and 0 <= y < 480}

def index(x, y, width):
    return x*480+(479-y) if width == 480 else y*800+x

def render(commands,width):
    frame=bytearray(struct.pack("<H",0x1234)*384000)
    status=bytearray()
    for cmd in commands:
        try:
            name,color,v=parse(cmd)
        except ValueError:
            status.append(1)
            continue
        status.append(0)
        if name=="clear":
            frame[:]=bytes(len(frame))
        else:
            for x,y in points(name,v):
                struct.pack_into("<H",frame,2*index(x,y,width),color)
    return bytes(status)+frame

# Shared cases also used by the optional QEMU firmware test.
CASES = [
    ["clear", "pixel red,800,480", "pixel blue,0,0", "pixel green,1,0"],
    ["line red,0,0,800,480", "line green,800,480,0,0",
     "line white,800,0,0,480", "line cyan,4,0,4,480"],
    ["rect red,10,20,50,60", "rect green,50,60,10,20",
     "fillrect blue,29,25,11,11", "fillsquare yellow,797,477,6",
     "square magenta,798,100,10", "fillrect cyan,0,0,0,0"],
    ["circle red,400,240,100", "circle green,0,0,35", "circle cyan,800,480,0",
     "fillcircle blue,120,100,33", "fillcircle white,799,0,50"],
    ["triangle yellow,50,10,20,80,100,80",
     "filltriangle red,100,100,160,40,130,170",
     "filltriangle green,210,100,240,170,270,40",
     "filltriangle blue,4,4,4,8,4,10"],
    ["text white,10,10,2,Hello, GIGA!", "text green,780,470,4,ABC",
     "text red,0,0,1, A a 09 ?!", "text blue,700,400,16,Hi"],
    ["pixel red,801,0", "rect red,1,2,3", "fillrect red,1,2,3,4,5",
     "circle red,0,0,801", "square red,0,0,0", "text red,0,0,0,abc",
     "text red,0,0,17,abc", "text red,0,0,1,", "triangle red,1,2,3,4,5,x",
     "pixel red,-1,0", "pixel nope,0,0", "clear "],
    ["clear", "fillrect red,800,480,0,0"],
    ["clear", "fillcircle green,400,240,800"],
]

class Model(unittest.TestCase):
    def test_commands(self):
        self.assertEqual(parse("clear"), ("clear",0,()))
        self.assertEqual(parse("line red,0,0,800,480"), ("line",0xf800,(0,0,799,479)))
        self.assertEqual(parse("line red,800,480,0,0"), ("line",0xf800,(799,479,0,0)))
        self.assertEqual(parse("circle red,0,0,800")[-1],(0,0,800))
        self.assertEqual(parse("text blue,0,0,16,a,b")[-1],(0,0,16,"a,b"))
        for cmd in CASES[6]+["line red,0,0,0,", "line red,0,0,0,0,1"]:
            with self.assertRaises(ValueError):
                parse(cmd)

    def test_lines(self):
        for a,b in [((0,0),(799,479)),((799,0),(0,479)),
                    ((5,0),(5,479)),((0,5),(799,5)),((6,7),(6,7)),
                    ((7,8),(10,9)),((7,8),(9,10)),((7,8),(10,6))]:
            p = list(pixels(a,b))
            self.assertEqual(p, list(pixels(b,a)))
            self.assertEqual(len(p), max(abs(a[0]-b[0]),abs(a[1]-b[1]))+1)
            self.assertEqual({p[0],p[-1]}, {a,b})
            self.assertTrue(all(0 <= x < 800 and 0 <= y < 480 for x,y in p))
            self.assertTrue(all(max(abs(x-u),abs(y-v)) == 1 for (x,y),(u,v) in zip(p,p[1:])))

    def test_rectangles(self):
        self.assertEqual(len(box(0,0,799,479)),384000)
        self.assertEqual(outline(2,3,5,7),outline(5,7,2,3))
        self.assertEqual(len(outline(2,3,5,7)),14)
        self.assertEqual(points("fillsquare",(798,478,12)),box(798,478,799,479))
        self.assertEqual(points("square",(799,479,10)),{(799,479)})

    def test_circles(self):
        self.assertEqual(circle(4,5,0),{(4,5)})
        self.assertEqual(len(circle(4,5,1)),4)
        self.assertEqual(len(disk(10,10,1)),5)
        self.assertEqual(len(disk(400,240,800)),384000)
        self.assertEqual(points("fillcircle",(0,0,1)),{(0,0),(1,0),(0,1)})
        for r in range(20):
            p=circle(40,40,r)
            self.assertEqual(p,{(80-x,y) for x,y in p})
            self.assertEqual(p,{(y,x) for x,y in p})

    def test_triangles(self):
        a,b,c=(0,0),(10,0),(0,10)
        self.assertEqual(len(triangle(a,b,c,True)),66)
        self.assertEqual(triangle(a,b,c,True),triangle(c,b,a,True))
        self.assertEqual(triangle((0,0),(0,2),(0,5),True),set(pixels((0,0),(0,5))))

    def test_font(self):
        self.assertEqual(len(GLYPHS),95)
        self.assertTrue(all(len(g)==7 and all(0<=v<32 for v in g) for g in GLYPHS))
        self.assertEqual(glyph_text(0,0,1," "),set())
        self.assertEqual(len(glyph_text(10,10,2,"A")),4*len(glyph_text(0,0,1,"A")))
        self.assertNotEqual(glyph_text(0,0,1,"A"),glyph_text(0,0,1,"a"))

    def test_mapping(self):
        for width in (480,800):
            addresses = {index(x,y,width) for x in range(800) for y in range(480)}
            self.assertEqual(addresses,set(range(384000)))
        self.assertEqual(index(0,0,480),479)
        self.assertEqual(index(799,479,480),799*480)

    def test_invalid_is_atomic(self):
        for width in (480,800):
            self.assertEqual(render(CASES[6],width),b"\x01"*len(CASES[6])+struct.pack("<H",0x1234)*384000)

    def test_word_update(self):
        for shift in (0,16):
            word = 0x12345678
            result = (word & ~(0xffff<<shift)) | (0xf800<<shift)
            self.assertEqual((result>>shift)&0xffff,0xf800)
            self.assertEqual((result>>(16-shift))&0xffff,(word>>(16-shift))&0xffff)

if __name__ == "__main__":
    unittest.main()
