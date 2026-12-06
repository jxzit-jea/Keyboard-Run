# Crocodile (Beast Evolution official roster, size class Medium, relative size 2.6, long and low).
# Built with the lihfolk-stud-voxel box rig (T-Rex jaw + Lion legs, reshaped; original design).
# Signature traits: long flat snout with an interlocking row of teeth, eyes and nostrils raised on top,
# double row of back scutes, splayed short legs, long heavy tail with a scute crest, cream belly.
# Clips: Idle, Walk (belly-high crawl), Attack (jaw-wide lunge snap), Hit (flinch), Win (death-roll spin).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Crocodile'
STUDS = 5.0
# olive-green hide in 4 tones (G2 scute tops, G1 main, G3 sides, G4 dark) + cream belly B1
PALETTE = dict(G1='76a04a', G2='92bb5e', G3='5f863c', G4='3f5a28', B1='d9d1a0', B2='bdb47f', TE='fffdf5',
               MO='b04a4a', NS='22301c', EY='1d2030', IR='f0c52e', WH='ffffff', CL='e8dfc0')
NOSTUD = ('EY', 'IR', 'WH', 'TE', 'CL')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.0, 0.26), (0, 0.0, 0.46), 'root'),
         ('head', (0, -0.62, 0.30), (0, -0.62, 0.52), 'body'),
         ('jaw', (0, -0.78, 0.26), (0, -1.40, 0.24), 'head'),
         ('tail1', (0, 0.50, 0.30), (0, 1.00, 0.26), 'body'),
         ('tail2', (0, 1.00, 0.26), (0, 1.46, 0.22), 'tail1'),
         ('tail3', (0, 1.46, 0.22), (0, 1.84, 0.18), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'leg.{s}', (0.30 * sx, -0.38, 0.24), (0.44 * sx, -0.44, 0.0), 'body'),
              (f'hind.{s}', (0.30 * sx, 0.40, 0.24), (0.44 * sx, 0.46, 0.0), 'body')]
HEAD = dict(scale=1.15, pivot=(0, -0.62, 0.30), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # body: wide flat torso, cream belly, scute rows
    span(-0.62, 0.56, -0.30, 0.30, 0.16, 0.42, 'G1', 'body')        # torso
    span(-0.56, 0.50, -0.24, 0.24, 0.12, 0.16, 'B1', 'body')        # belly
    sym(-0.56, 0.50, 0.30, 0.34, 0.18, 0.36, 'G3', 'body')           # side step
    sym(-0.50, 0.46, 0.34, 0.36, 0.20, 0.26, 'B2', 'body')           # pale lower flank
    span(-0.56, 0.52, -0.24, 0.24, 0.42, 0.45, 'G2', 'body')        # back
    for y in (-0.48, -0.32, -0.16, 0.0, 0.16, 0.32):                 # double scute row
        sym(y, y + 0.10, 0.05, 0.13, 0.45, 0.50, 'G4', 'body')
        sym(y + 0.02, y + 0.08, 0.18, 0.24, 0.45, 0.48, 'G3', 'body')
    # head: long flat snout, raised eye bumps and nostril bump, tooth row
    span(-0.82, -0.56, -0.22, 0.22, 0.22, 0.44, 'G1', 'head')       # skull
    span(-1.46, -0.82, -0.15, 0.15, 0.26, 0.38, 'G1', 'head')       # snout
    span(-1.52, -1.40, -0.17, 0.17, 0.26, 0.38, 'G1', 'head')       # snout bulb
    span(-1.40, -0.82, -0.11, 0.11, 0.38, 0.41, 'G2', 'head')       # snout ridge
    span(-1.52, -1.42, -0.08, 0.08, 0.38, 0.42, 'G3', 'head')       # nostril bump
    for sx in (1, -1):
        span(-1.50, -1.46, 0.02 * sx, 0.06 * sx, 0.42, 0.425, 'NS', 'head')
        span(-0.80, -0.62, 0.08 * sx, 0.22 * sx, 0.44, 0.52, 'G2', 'head')     # eye bump
        span(-0.81, -0.80, 0.10 * sx, 0.20 * sx, 0.45, 0.51, 'EY', 'head')
        span(-0.815, -0.81, 0.12 * sx, 0.18 * sx, 0.46, 0.50, 'IR', 'head')
        span(-0.815, -0.81, 0.145 * sx, 0.155 * sx, 0.46, 0.50, 'EY', 'head')  # slit pupil
        span(-0.82, -0.815, 0.16 * sx, 0.18 * sx, 0.485, 0.50, 'WH', 'head')
        span(-0.76, -0.64, 0.22 * sx, 0.225 * sx, 0.46, 0.50, 'EY', 'head')    # side eye
        for y in (-1.48, -1.34, -1.20, -1.06, -0.92):                          # upper teeth
            span(y, y + 0.04, 0.12 * sx, 0.16 * sx, 0.20, 0.27, 'TE', 'head')
    # lower jaw: long, cream underside, teeth pointing up between the upper ones
    span(-1.46, -0.70, -0.15, 0.15, 0.16, 0.26, 'G1', 'jaw')
    span(-1.44, -0.72, -0.12, 0.12, 0.13, 0.16, 'B1', 'jaw')
    span(-1.42, -0.74, -0.10, 0.10, 0.26, 0.265, 'MO', 'jaw')
    for sx in (1, -1):
        for y in (-1.41, -1.27, -1.13, -0.99, -0.85):
            span(y, y + 0.04, 0.11 * sx, 0.15 * sx, 0.25, 0.31, 'TE', 'jaw')
    # legs: short, splayed out, clawed
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.48, -0.30), (f'hind.{s}', 0.32, 0.52)):
            span(y0, y1, 0.30 * sx, 0.46 * sx, 0.12, 0.28, 'G1', b)            # upper leg out to the side
            span(y0 + 0.02, y1 - 0.02, 0.40 * sx, 0.52 * sx, 0.04, 0.16, 'G3', b)
            span(y0 - 0.06, y1 + 0.02, 0.38 * sx, 0.56 * sx, 0.0, 0.05, 'G3', b)   # foot
            for dx in (0.41, 0.47, 0.53):
                span(y0 - 0.10, y0 - 0.06, (dx - 0.015) * sx, (dx + 0.015) * sx, 0.0, 0.04, 'CL', b)
    # tail: thick, tapering, flattened, crest of scutes on top
    K.limb((0, 0.48, 0.30), (0, 1.02, 0.26), 0.48, 0.26, 'G1', 'tail1')
    K.limb((0, 1.00, 0.26), (0, 1.48, 0.22), 0.34, 0.20, 'G1', 'tail2', extend=0.02)
    K.limb((0, 1.46, 0.22), (0, 1.88, 0.18), 0.20, 0.14, 'G1', 'tail3', extend=0.02)
    for y, z, w, bone in ((0.58, 0.43, 0.10, 'tail1'), (0.74, 0.42, 0.10, 'tail1'), (0.90, 0.41, 0.09, 'tail1'),
                          (1.08, 0.36, 0.08, 'tail2'), (1.22, 0.35, 0.07, 'tail2'), (1.36, 0.34, 0.06, 'tail2'),
                          (1.54, 0.29, 0.05, 'tail3'), (1.68, 0.28, 0.04, 'tail3')):
        sym(y, y + 0.08, 0.02, 0.02 + w, z - 0.03, z + 0.03, 'G4', bone)


def idle(f):
    ph = TAU * f / 120
    return {'body': (0.6 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 4 * S(TAU * f / 240)), 'jaw': (2 + 2 * S(ph), 0, 0),
            'tail1': (0, 0, 5 * S(ph)), 'tail2': (0, 0, 8 * S(ph - 0.6)), 'tail3': (0, 0, 12 * S(ph - 1.2))}


def walk(f):   # crawl: diagonal pairs, body S-curve, tail swings opposite
    ph = TAU * f / 26; c = math.cos(ph)
    a = 26 * S(ph)
    return {'leg.L': (-a, 0, 10 * S(ph)), 'hind.R': (-a, 0, -10 * S(ph)), 'leg.R': (a, 0, -10 * S(ph)), 'hind.L': (a, 0, 10 * S(ph)),
            'body': (0, 0, 6 * S(ph)), 'head': (0, 0, -8 * S(ph)),
            'tail1': (0, 0, -10 * S(ph)), 'tail2': (0, 0, -12 * S(ph - 0.6)), 'tail3': (0, 0, -16 * S(ph - 1.2)),
            'root_loc': (0, 0, 0.02 * abs(c))}


def attack(f):   # jaw gapes and head lifts (12 f), lunge and snap shut (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-6 * w + 4 * l, 0, 0), 'head': (-16 * w + 6 * l, 0, 0), 'jaw': (40 * w, 0, 0),
            'leg.L': (-20 * l, 0, 0), 'leg.R': (-20 * l, 0, 0), 'hind.L': (20 * l, 0, 0), 'hind.R': (20 * l, 0, 0),
            'tail1': (0, 0, 14 * w - 10 * l), 'tail2': (0, 0, 10 * w),
            'root_loc': (0, 0.08 * w - 0.42 * l, 0.04 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-4 * k, 10 * k, 6 * k), 'head': (-10 * k, 0, -14 * k), 'jaw': (14 * k, 0, 0),
            'tail1': (0, 0, 16 * k), 'tail2': (0, 0, 12 * k), 'root_loc': (0, 0.14 * k, 0)}


def win(f):   # death roll: a full spin around the long axis, then a jaw clap
    u = min(f / 36, 1)
    roll = 360 * EASE(u)
    clap = max(0, S(TAU * (f - 36) / 12)) if f >= 36 else 0
    return {'body': (0, roll, 0), 'jaw': (30 * clap, 0, 0), 'head': (-10 * clap, 0, 0),
            'leg.L': (0, 0, -30 * S(math.pi * u)), 'leg.R': (0, 0, 30 * S(math.pi * u)),
            'tail1': (0, 0, 12 * S(TAU * f / 20)), 'root_loc': (0, 0, 0.18 * S(math.pi * u))}


CLIPS = {'Walk': (26, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (120, idle)}
PREVIEW = dict(target=(0, 0.1, 0.3), ortho=3.6, shots=[('Attack', 11), ('Win', 18)], loop='Walk', player=9)
