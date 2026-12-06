# Mammoth (Beast Evolution official roster, size class Giant, relative size 4.2).
# Built with the lihfolk-stud-voxel box rig (from our Elephant rig; original design).
# Signature traits: tall domed head, high shoulder hump sloping to a low rear, shaggy brown wool hanging
# in stepped fringes, small furry ears, long ivory tusks curving out and up, woolly trunk, pillar legs.
# Clips: Idle, Walk (heavy stride), Attack (tusk sweep), Hit (flinch), Win (rear + trumpet).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Mammoth'
STUDS = 5.0
# wool in 4 tones (U2 tops, U1 main, U3 fringe/sides, U4 dark) + skin, ivory tusks, nails
PALETTE = dict(U1='96603a', U2='b07848', U3='774c2a', U4='54351e', SK='5a4a42', IV='f4ecd6', ID='d9cdaa',
               NL='e3dccb', MO='8a3a46', EY='1d2030', IR='3a2a1e', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'IV', 'ID')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.74), (0, 0.04, 1.40), 'root'),
         ('head', (0, -0.48, 1.16), (0, -0.48, 1.62), 'body'),
         ('trunk1', (0, -0.98, 1.10), (0, -1.06, 0.80), 'head'),
         ('trunk2', (0, -1.06, 0.80), (0, -1.08, 0.50), 'trunk1'),
         ('trunk3', (0, -1.08, 0.50), (0, -1.02, 0.28), 'trunk2'),
         ('tail', (0, 0.62, 1.02), (0, 0.68, 0.80), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.30 * sx, -0.62, 1.40), (0.40 * sx, -0.62, 1.30), 'head'),
              (f'leg.{s}', (0.26 * sx, -0.30, 0.70), (0.26 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.26 * sx, 0.40, 0.70), (0.26 * sx, 0.40, 0.0), 'body')]
HEAD = dict(scale=1.05, pivot=(0, -0.48, 1.16), bones=('head', 'trunk1', 'trunk2', 'trunk3', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: high hump at the shoulders, sloping back, wool fringe hanging below
    span(-0.46, 0.62, -0.42, 0.42, 0.62, 1.20, 'U1', 'body')        # core
    span(-0.46, 0.20, -0.40, 0.40, 1.20, 1.40, 'U1', 'body')        # shoulder mass
    span(-0.36, 0.06, -0.30, 0.30, 1.40, 1.52, 'U2', 'body')        # hump
    span(-0.26, -0.04, -0.20, 0.20, 1.52, 1.56, 'U2', 'body')
    span(0.20, 0.62, -0.34, 0.34, 1.20, 1.26, 'U2', 'body')         # lower back
    sym(-0.42, 0.58, 0.42, 0.47, 0.66, 1.30, 'U3', 'body')           # side step
    for y in (-0.42, -0.22, -0.02, 0.18, 0.38):                      # stepped wool fringe along the belly
        sym(y, y + 0.16, 0.30, 0.48, 0.50, 0.66, 'U3', 'body')
        span(y + 0.02, y + 0.14, -0.30, 0.30, 0.54, 0.62, 'U4', 'body')
    span(0.62, 0.68, -0.34, 0.34, 0.72, 1.16, 'U1', 'body')         # rump
    # legs: pillars wrapped in wool, toenails
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.44, -0.16), (f'hind.{s}', 0.26, 0.54)):
            span(y0, y1, 0.12 * sx, 0.40 * sx, 0.06, 0.70, 'U1', b)
            span(y0 - 0.02, y1 + 0.02, 0.11 * sx, 0.42 * sx, 0.22, 0.46, 'U3', b)   # wool cuff
            span(y0 - 0.01, y1 + 0.01, 0.11 * sx, 0.41 * sx, 0.0, 0.06, 'SK', b)
            for dx in (0.17, 0.26, 0.35):
                span(y0 - 0.02, y0 - 0.01, (dx - 0.03) * sx, (dx + 0.03) * sx, 0.01, 0.07, 'NL', b)
    # head: tall dome with a wool cap, small eyes, long curving tusks
    span(-0.98, -0.52, -0.28, 0.28, 0.94, 1.52, 'U1', 'head')       # skull
    span(-0.92, -0.58, -0.22, 0.22, 1.52, 1.70, 'U2', 'head')       # tall dome
    span(-0.84, -0.64, -0.14, 0.14, 1.70, 1.76, 'U2', 'head')
    sym(-0.90, -0.58, 0.28, 0.31, 1.00, 1.44, 'U3', 'head')
    span(-1.02, -0.94, -0.18, 0.18, 0.98, 1.24, 'U1', 'head')       # trunk base
    for sx in (1, -1):
        span(-0.99, -0.97, 0.13 * sx, 0.23 * sx, 1.24, 1.32, 'EY', 'head')
        span(-0.995, -0.99, 0.15 * sx, 0.21 * sx, 1.25, 1.30, 'IR', 'head')
        span(-1.00, -0.995, 0.18 * sx, 0.21 * sx, 1.30, 1.315, 'WH', 'head')
        span(-1.00, -0.97, 0.11 * sx, 0.25 * sx, 1.32, 1.37, 'U3', 'head')        # brow wool
        # tusks: forward and down, then out and up in steps
        span(-1.14, -0.94, 0.13 * sx, 0.21 * sx, 0.90, 0.98, 'IV', 'head')
        span(-1.30, -1.12, 0.17 * sx, 0.25 * sx, 0.82, 0.92, 'IV', 'head')
        span(-1.44, -1.28, 0.23 * sx, 0.31 * sx, 0.86, 0.96, 'IV', 'head')
        span(-1.54, -1.42, 0.29 * sx, 0.36 * sx, 0.96, 1.08, 'IV', 'head')
        span(-1.58, -1.50, 0.33 * sx, 0.38 * sx, 1.08, 1.18, 'ID', 'head')
    span(-0.98, -0.80, -0.12, 0.12, 0.90, 0.94, 'MO', 'head')
    # trunk: woolly top, dark rings
    K.limb((0, -0.98, 1.12), (0, -1.06, 0.78), 0.26, 0.24, 'U1', 'trunk1')
    K.limb((0, -1.06, 0.82), (0, -1.08, 0.48), 0.20, 0.18, 'U1', 'trunk2', extend=0.02)
    K.limb((0, -1.08, 0.52), (0, -1.02, 0.26), 0.15, 0.14, 'SK', 'trunk3', extend=0.02)
    K.limb((0, -1.02, 0.30), (0, -0.94, 0.24), 0.16, 0.15, 'SK', 'trunk3')
    for z, w, bone in ((0.98, 0.27, 'trunk1'), (0.86, 0.26, 'trunk1'), (0.70, 0.21, 'trunk2'), (0.58, 0.21, 'trunk2')):
        y = -1.04 if bone == 'trunk1' else -1.07
        span(y - w / 2, y + w / 2, -w / 2, w / 2, z, z + 0.025, 'U4', bone)
    # ears: small, round, furry
    for sx, s in K.sides():
        b = f'ear.{s}'
        span(-0.70, -0.58, 0.26 * sx, 0.40 * sx, 1.24, 1.44, 'U3', b)
        span(-0.705, -0.70, 0.29 * sx, 0.37 * sx, 1.27, 1.40, 'U4', b)
    # tail: short, woolly tuft
    K.limb((0, 0.64, 1.04), (0, 0.70, 0.84), 0.08, 0.08, 'U3', 'tail')
    K.limb((0, 0.70, 0.86), (0, 0.72, 0.74), 0.12, 0.12, 'U4', 'tail')


def idle(f):
    ph = TAU * f / 120
    return {'body': (1 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 4 * S(TAU * f / 240)),
            'trunk1': (6 * S(ph), 0, 4 * S(ph * 0.5)), 'trunk2': (8 * S(ph - 0.6), 0, 0), 'trunk3': (-14 * S(ph - 1.2), 0, 0),
            'ear.L': (0, 0, -6 * S(ph * 2)), 'ear.R': (0, 0, 6 * S(ph * 2)), 'tail': (0, 0, 12 * S(ph * 2))}


def walk(f):
    ph = TAU * f / 30; c = math.cos(ph)
    a = 20 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 2 * S(ph)), 'head': (3 * abs(S(ph)), 0, -3 * S(ph)),
            'trunk1': (0, 0, 8 * S(ph - 0.6)), 'trunk2': (6 * c, 0, 10 * S(ph - 1.2)), 'trunk3': (-8, 0, 12 * S(ph - 1.8)),
            'tail': (0, 0, 10 * S(ph)), 'root_loc': (0, 0, 0.03 * abs(S(ph)))}


def attack(f):   # head low and turned (12 f), sweep the tusks across and up (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (4 * w - 4 * l, 0, 8 * w - 8 * l), 'head': (20 * w - 26 * l, 0, 24 * w - 30 * l),
            'trunk1': (-20 * l, 0, 0), 'trunk2': (-20 * l, 0, 0), 'trunk3': (-20 * l, 0, 0),
            'leg.L': (-10 * l, 0, 0), 'leg.R': (-10 * l, 0, 0),
            'root_loc': (0, 0.04 * w - 0.30 * l, 0.04 * l)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-6 * k, 0, 4 * k), 'head': (-10 * k, 0, -8 * k), 'trunk1': (20 * k, 0, 0), 'trunk2': (20 * k, 0, 0),
            'root_loc': (0, 0.10 * k, 0)}


def win(f):
    t = EASE(min(f / 18, 1))
    ph = TAU * f / 16
    return {'body': (-28 * t, 0, 0), 'head': (-12 * t, 0, 0),
            'trunk1': (-70 * t, 0, 0), 'trunk2': (-50 * t, 0, 6 * S(ph)), 'trunk3': (-40 * t, 0, 0),
            'ear.L': (0, 0, -20 * t - 8 * S(ph)), 'ear.R': (0, 0, 20 * t + 8 * S(ph)),
            'leg.L': (-50 * t, 0, 0), 'leg.R': (-40 * t, 0, 0), 'hind.L': (28 * t, 0, 0), 'hind.R': (28 * t, 0, 0),
            'root_loc': (0, 0.14 * t, 0.30 * t)}


CLIPS = {'Walk': (30, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (120, idle)}
PREVIEW = dict(target=(0, -0.1, 1.0), ortho=4.0, shots=[('Attack', 12), ('Win', 30)], loop='Walk', player=9)
