# Elephant (Beast Evolution official roster, size class Giant, relative size 3.7).
# Built with the lihfolk-stud-voxel box rig (original design; heavy quadruped with a 3-bone trunk).
# Signature traits: huge grey barrel body, pillar legs with pale toenails, big flapping ears,
# long segmented trunk curling at the tip, short ivory tusks, domed forehead, thin tail with a tuft.
# Clips: Idle, Walk (heavy stride), Attack (trunk raise + tusk ram), Hit (flinch), Win (rear + trumpet).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Elephant'
STUDS = 5.0
# grey hide in 4 tones (E2 tops, E1 main, E3 sides/wrinkles, E4 dark) + pink inner ear, ivory tusks, nails
PALETTE = dict(E1='a09ea2', E2='b8b6ba', E3='858388', E4='68666c', PK='d9a0a8', IV='f4ecd6', NL='e3dccb',
               MO='8a3a46', EY='1d2030', IR='3a2a1e', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'IV')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.74), (0, 0.04, 1.30), 'root'),
         ('head', (0, -0.50, 1.10), (0, -0.50, 1.50), 'body'),
         ('trunk1', (0, -0.98, 1.06), (0, -1.06, 0.78), 'head'),
         ('trunk2', (0, -1.06, 0.78), (0, -1.08, 0.48), 'trunk1'),
         ('trunk3', (0, -1.08, 0.48), (0, -1.02, 0.26), 'trunk2'),
         ('tail', (0, 0.62, 1.10), (0, 0.70, 0.74), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.34 * sx, -0.60, 1.30), (0.62 * sx, -0.52, 1.10), 'head'),
              (f'leg.{s}', (0.24 * sx, -0.30, 0.70), (0.24 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.24 * sx, 0.40, 0.70), (0.24 * sx, 0.40, 0.0), 'body')]
HEAD = dict(scale=1.05, pivot=(0, -0.50, 1.10), bones=('head', 'trunk1', 'trunk2', 'trunk3', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: massive barrel, back sloping down to the rump
    span(-0.46, 0.62, -0.40, 0.40, 0.66, 1.30, 'E1', 'body')        # core
    span(-0.38, 0.54, -0.32, 0.32, 0.58, 0.66, 'E3', 'body')        # belly
    sym(-0.40, 0.56, 0.40, 0.45, 0.72, 1.24, 'E3', 'body')           # side step
    span(-0.40, 0.40, -0.34, 0.34, 1.30, 1.38, 'E2', 'body')        # back
    span(-0.30, 0.10, -0.26, 0.26, 1.38, 1.42, 'E2', 'body')        # shoulder peak
    span(0.62, 0.68, -0.32, 0.32, 0.74, 1.20, 'E1', 'body')         # rump
    for y in (-0.10, 0.20):                                           # wrinkle bands on the sides
        sym(y, y + 0.03, 0.45, 0.46, 0.76, 1.20, 'E4', 'body')
    # legs: pillars, toenails
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.44, -0.16), (f'hind.{s}', 0.26, 0.54)):
            span(y0, y1, 0.10 * sx, 0.38 * sx, 0.06, 0.72, 'E1', b)
            span(y0 + 0.02, y1 - 0.02, 0.38 * sx, 0.40 * sx, 0.10, 0.66, 'E3', b)
            span(y0 - 0.02, y1 + 0.02, 0.09 * sx, 0.39 * sx, 0.0, 0.06, 'E3', b)       # foot pad
            for dx in (0.15, 0.24, 0.33):
                span(y0 - 0.03, y0 - 0.02, (dx - 0.03) * sx, (dx + 0.03) * sx, 0.01, 0.07, 'NL', b)
            span(y0 - 0.01, y0, 0.10 * sx, 0.38 * sx, 0.30, 0.33, 'E4', b)          # knee wrinkle
    # head: domed forehead, small eyes, tusks
    span(-1.00, -0.54, -0.30, 0.30, 0.90, 1.44, 'E1', 'head')       # skull
    span(-0.94, -0.60, -0.24, 0.24, 1.44, 1.54, 'E2', 'head')       # dome
    span(-0.86, -0.66, -0.16, 0.16, 1.54, 1.58, 'E2', 'head')
    sym(-0.92, -0.60, 0.30, 0.33, 0.96, 1.36, 'E3', 'head')          # cheek step
    span(-1.04, -0.96, -0.18, 0.18, 0.96, 1.20, 'E1', 'head')       # trunk base
    for sx in (1, -1):
        span(-1.01, -0.99, 0.14 * sx, 0.24 * sx, 1.18, 1.26, 'EY', 'head')
        span(-1.015, -1.01, 0.16 * sx, 0.22 * sx, 1.19, 1.24, 'IR', 'head')
        span(-1.02, -1.015, 0.19 * sx, 0.22 * sx, 1.24, 1.255, 'WH', 'head')
        span(-1.02, -0.99, 0.12 * sx, 0.26 * sx, 1.26, 1.30, 'E3', 'head')       # brow
        span(-1.12, -0.96, 0.12 * sx, 0.20 * sx, 0.90, 0.98, 'IV', 'head')       # tusk
        span(-1.18, -1.10, 0.13 * sx, 0.19 * sx, 0.94, 1.02, 'IV', 'head')       # tusk tip turns up
    span(-1.00, -0.80, -0.14, 0.14, 0.86, 0.90, 'MO', 'head')       # mouth under the trunk
    # trunk: three tapering segments with wrinkle rings, curled tip
    K.limb((0, -0.98, 1.08), (0, -1.06, 0.76), 0.26, 0.24, 'E1', 'trunk1')
    K.limb((0, -1.06, 0.80), (0, -1.08, 0.46), 0.20, 0.18, 'E1', 'trunk2', extend=0.02)
    K.limb((0, -1.08, 0.50), (0, -1.02, 0.24), 0.15, 0.14, 'E1', 'trunk3', extend=0.02)
    K.limb((0, -1.02, 0.28), (0, -0.94, 0.22), 0.16, 0.15, 'E3', 'trunk3')
    for z, w, bone in ((0.96, 0.27, 'trunk1'), (0.86, 0.26, 'trunk1'), (0.70, 0.21, 'trunk2'), (0.58, 0.21, 'trunk2'), (0.40, 0.16, 'trunk3')):
        y = -1.04 if bone == 'trunk1' else (-1.07 if bone == 'trunk2' else -1.06)
        span(y - w / 2, y + w / 2, -w / 2, w / 2, z, z + 0.025, 'E4', bone)
    # ears: big flat flaps, pink inner face
    for sx, s in K.sides():
        b = f'ear.{s}'
        span(-0.62, -0.54, 0.30 * sx, 0.70 * sx, 0.96, 1.42, 'E1', b)
        span(-0.60, -0.54, 0.70 * sx, 0.76 * sx, 1.02, 1.34, 'E3', b)
        span(-0.60, -0.54, 0.34 * sx, 0.62 * sx, 0.86, 0.96, 'E3', b)
        span(-0.625, -0.62, 0.36 * sx, 0.66 * sx, 1.00, 1.36, 'PK', b)
    # tail: thin, dark tuft
    K.limb((0, 0.64, 1.10), (0, 0.72, 0.78), 0.06, 0.06, 'E3', 'tail')
    K.limb((0, 0.72, 0.80), (0, 0.74, 0.70), 0.09, 0.09, 'E4', 'tail')


def idle(f):
    ph = TAU * f / 120
    return {'body': (1 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 4 * S(TAU * f / 240)),
            'trunk1': (6 * S(ph), 0, 4 * S(ph * 0.5)), 'trunk2': (8 * S(ph - 0.6), 0, 0), 'trunk3': (-14 * S(ph - 1.2), 0, 0),
            'ear.L': (0, 0, -8 * S(ph * 2)), 'ear.R': (0, 0, 8 * S(ph * 2)), 'tail': (0, 0, 12 * S(ph * 2))}


def walk(f):   # heavy stride: diagonal pairs, head nods, trunk sways, ears flap
    ph = TAU * f / 30; c = math.cos(ph)
    a = 20 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 2 * S(ph)), 'head': (3 * abs(S(ph)), 0, -3 * S(ph)),
            'trunk1': (0, 0, 8 * S(ph - 0.6)), 'trunk2': (6 * c, 0, 10 * S(ph - 1.2)), 'trunk3': (-8, 0, 12 * S(ph - 1.8)),
            'ear.L': (0, 0, -10 * S(ph * 2)), 'ear.R': (0, 0, 10 * S(ph * 2)), 'tail': (0, 0, 10 * S(ph)),
            'root_loc': (0, 0, 0.03 * abs(S(ph)))}


def attack(f):   # trunk up, head back (12 f), ram forward with the tusks, trunk whip (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-8 * w + 6 * l, 0, 0), 'head': (-20 * w + 22 * l, 0, 0),
            'trunk1': (-60 * w + 30 * l, 0, 0), 'trunk2': (-40 * w + 30 * l, 0, 0), 'trunk3': (-30 * w + 20 * l, 0, 0),
            'ear.L': (0, 0, -30 * w), 'ear.R': (0, 0, 30 * w),
            'leg.L': (-20 * w - 10 * l, 0, 0), 'leg.R': (-10 * l, 0, 0), 'hind.L': (10 * l, 0, 0), 'hind.R': (10 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.34 * l, 0.06 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-6 * k, 0, 4 * k), 'head': (-10 * k, 0, -8 * k), 'trunk1': (20 * k, 0, 0), 'trunk2': (20 * k, 0, 0),
            'ear.L': (0, 0, -20 * k), 'ear.R': (0, 0, 20 * k), 'root_loc': (0, 0.10 * k, 0)}


def win(f):   # rear up on the hind legs, trunk raised high, trumpet with flapping ears
    t = EASE(min(f / 18, 1))
    ph = TAU * f / 16
    return {'body': (-30 * t, 0, 0), 'head': (-10 * t, 0, 0),
            'trunk1': (-70 * t, 0, 0), 'trunk2': (-50 * t, 0, 6 * S(ph)), 'trunk3': (-40 * t, 0, 0),
            'ear.L': (0, 0, -30 * t - 10 * S(ph)), 'ear.R': (0, 0, 30 * t + 10 * S(ph)),
            'leg.L': (-50 * t, 0, 0), 'leg.R': (-40 * t, 0, 0), 'hind.L': (30 * t, 0, 0), 'hind.R': (30 * t, 0, 0),
            'root_loc': (0, 0.14 * t, 0.30 * t)}


CLIPS = {'Walk': (30, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (120, idle)}
PREVIEW = dict(target=(0, -0.1, 0.9), ortho=3.8, shots=[('Attack', 12), ('Win', 30)], loop='Walk', player=9)
