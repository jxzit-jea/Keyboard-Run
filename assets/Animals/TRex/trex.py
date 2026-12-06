# T-Rex (Beast Evolution official roster, size class Colossal, relative size 4.4; unlock gamepass or coins, open).
# Built with the lihfolk-stud-voxel box rig (original design; body plan from our Wolf rig, biped legs).
# Signature traits: huge boxy head with a long jaw and a row of fangs, angry brow ridges, tiny two-claw arms,
# thick hind legs with three-toed clawed feet, long balancing tail, dark chevron stripes on a green back.
# Collision note: the in-game collision box ignores the tail (AnimalService uses 0.45 x the bounding depth).
# Clips: Idle, Walk (stomp), Attack (bite: rear back, lunge, snap, recover), Hit (flinch), Win (roar).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'TRex'
STUDS = 5.0
# green hide in 4 tones with fixed jobs (T2 tops, T1 main, T3 sides/arms, T4 cream belly/jaw) + dark stripes ST
PALETTE = dict(T1='5f9e4a', T2='7cbb5d', T3='497f39', T4='e0d8a0', ST='2f5a28', CL='f1e8d0', TE='fffdf5',
               MO='7a2a3a', NS='22301c', EY='1d2030', IR='ffcc2e', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE', 'CL')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.05, 0.98), (0, 0.05, 1.22), 'root'),
         ('head', (0, -0.42, 1.10), (0, -0.42, 1.50), 'body'),
         ('jaw', (0, -0.66, 1.22), (0, -1.10, 1.14), 'head'),
         ('tail1', (0, 0.40, 1.02), (0, 0.90, 0.96), 'body'),
         ('tail2', (0, 0.90, 0.96), (0, 1.40, 0.86), 'tail1'),
         ('tail3', (0, 1.40, 0.86), (0, 1.86, 0.80), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'arm.{s}', (0.24 * sx, -0.42, 0.92), (0.26 * sx, -0.62, 0.74), 'body'),
              (f'leg.{s}', (0.30 * sx, 0.06, 0.96), (0.30 * sx, 0.06, 0.0), 'body')]
HEAD = dict(scale=1.35, pivot=(0, -0.42, 1.10), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # torso: deep chest, tilted forward, stripes on the back
    span(-0.40, 0.40, -0.30, 0.30, 0.70, 1.20, 'T1', 'body')        # torso
    span(-0.52, -0.30, -0.25, 0.25, 0.64, 1.12, 'T1', 'body')       # chest
    span(-0.50, 0.32, -0.24, 0.24, 0.62, 0.70, 'T4', 'body')        # belly
    span(-0.55, -0.40, -0.20, 0.20, 0.66, 0.98, 'T4', 'body')       # throat/chest plate
    sym(-0.36, 0.36, 0.30, 0.33, 0.76, 1.10, 'T3', 'body')           # side step
    span(-0.36, 0.40, -0.22, 0.22, 1.20, 1.27, 'T2', 'body')        # back ridge
    for y in (-0.30, -0.12, 0.06, 0.24):                              # chevron stripes over the back and sides
        span(y, y + 0.08, -0.225, 0.225, 1.20, 1.28, 'ST', 'body')
        sym(y + 0.03, y + 0.11, 0.33, 0.335, 0.92, 1.10, 'ST', 'body')
    # head (scaled 1.35 at the neck): huge box skull, long snout, fangs, brow ridges
    span(-0.62, -0.36, -0.21, 0.21, 0.96, 1.38, 'T1', 'head')       # neck
    span(-1.00, -0.56, -0.25, 0.25, 1.22, 1.58, 'T1', 'head')       # skull
    span(-1.22, -0.98, -0.19, 0.19, 1.24, 1.48, 'T1', 'head')       # snout
    span(-1.18, -0.60, -0.18, 0.18, 1.58, 1.62, 'T2', 'head')       # skull top
    span(-1.20, -0.98, -0.12, 0.12, 1.48, 1.52, 'T2', 'head')       # snout top
    for y in (-0.88, -0.74):                                          # head stripes
        span(y, y + 0.06, -0.185, 0.185, 1.58, 1.63, 'ST', 'head')
    for sx in (1, -1):
        span(-0.90, -0.70, 0.15 * sx, 0.26 * sx, 1.58, 1.66, 'T3', 'head')       # brow ridge
        span(-1.225, -1.22, 0.06 * sx, 0.11 * sx, 1.41, 1.46, 'NS', 'head')      # nostril
        for y in (-1.18, -1.08, -0.98, -0.88, -0.78):                             # upper fangs
            span(y, y + 0.05, 0.13 * sx, 0.18 * sx, 1.16, 1.24, 'TE', 'head')
        # eye on the side-front of the skull, under the brow (sunken: dark socket, yellow iris, slit)
        span(-0.88, -0.74, 0.25 * sx, 0.26 * sx, 1.42, 1.54, 'EY', 'head')
        span(-0.86, -0.76, 0.26 * sx, 0.265 * sx, 1.44, 1.52, 'IR', 'head')
        span(-0.815, -0.80, 0.265 * sx, 0.27 * sx, 1.44, 1.52, 'EY', 'head')
        span(-0.85, -0.83, 0.265 * sx, 0.27 * sx, 1.49, 1.51, 'WH', 'head')
        span(-1.005, -1.00, 0.13 * sx, 0.23 * sx, 1.44, 1.52, 'EY', 'head')      # front-facing eye glint
        span(-1.01, -1.005, 0.15 * sx, 0.20 * sx, 1.45, 1.50, 'IR', 'head')
    # lower jaw: long, cream underside, lower teeth
    span(-1.14, -0.62, -0.17, 0.17, 1.10, 1.22, 'T1', 'jaw')
    span(-1.12, -0.64, -0.15, 0.15, 1.06, 1.10, 'T4', 'jaw')
    span(-1.10, -0.66, -0.12, 0.12, 1.22, 1.225, 'MO', 'jaw')
    for sx in (1, -1):
        for y in (-1.10, -0.98, -0.86):
            span(y, y + 0.04, 0.12 * sx, 0.16 * sx, 1.22, 1.27, 'TE', 'jaw')
    # tiny arms with two claws
    for sx, s in K.sides():
        b = f'arm.{s}'
        span(-0.50, -0.38, 0.22 * sx, 0.31 * sx, 0.80, 0.94, 'T3', b)
        span(-0.62, -0.48, 0.23 * sx, 0.30 * sx, 0.74, 0.82, 'T3', b)
        for dx in (0.245, 0.285):
            span(-0.66, -0.62, (dx - 0.015) * sx, (dx + 0.015) * sx, 0.70, 0.78, 'CL', b)
    # legs: thick thigh, shin, big three-toed feet with claws
    for sx, s in K.sides():
        b = f'leg.{s}'
        span(-0.20, 0.28, 0.24 * sx, 0.46 * sx, 0.54, 1.08, 'T1', b)     # thigh
        span(-0.14, 0.22, 0.46 * sx, 0.49 * sx, 0.62, 1.00, 'T2', b)     # thigh outer (light: reads from the side)
        span(-0.07, 0.15, 0.25 * sx, 0.41 * sx, 0.12, 0.56, 'T1', b)     # shin
        span(-0.26, 0.14, 0.23 * sx, 0.43 * sx, 0.0, 0.12, 'T1', b)      # foot
        span(0.14, 0.20, 0.28 * sx, 0.38 * sx, 0.0, 0.08, 'T3', b)       # heel spur
        for dx in (0.265, 0.33, 0.395):
            span(-0.32, -0.26, (dx - 0.03) * sx, (dx + 0.03) * sx, 0.0, 0.07, 'CL', b)
    # tail: long, tapering, stripes on top
    K.limb((0, 0.38, 1.02), (0, 0.92, 0.96), 0.46, 0.40, 'T1', 'tail1')
    K.limb((0, 0.90, 0.96), (0, 1.42, 0.86), 0.32, 0.28, 'T1', 'tail2', extend=0.02)
    K.limb((0, 1.40, 0.86), (0, 1.88, 0.80), 0.18, 0.16, 'T1', 'tail3', extend=0.02)
    for y0, y1, z, w in ((0.50, 0.60, 1.22, 0.30), (0.74, 0.84, 1.20, 0.26), (1.06, 1.14, 1.02, 0.20), (1.30, 1.36, 0.98, 0.16)):
        bone = 'tail1' if y1 <= 0.9 else 'tail2'
        span(y0, y1, -w / 2, w / 2, z - 0.02, z + 0.02, 'ST', bone)


def idle(f):
    ph = TAU * f / 100
    return {'body': (2 * S(ph), 0, 0), 'head': (-3 * S(ph + 0.6), 0, 6 * S(TAU * f / 200)),
            'jaw': (4 + 4 * S(ph), 0, 0), 'arm.L': (8 * S(ph * 2), 0, 0), 'arm.R': (8 * S(ph * 2 + 1), 0, 0),
            'tail1': (0, 0, 6 * S(ph)), 'tail2': (0, 0, 9 * S(ph - 0.6)), 'tail3': (0, 0, 12 * S(ph - 1.2))}


def walk(f):   # stomp: alternate legs, body rolls over the planted leg, head counter-bobs, tail sways
    ph = TAU * f / 26; c = math.cos(ph)
    a = 28 * S(ph)
    return {'leg.L': (-a, 0, 0), 'leg.R': (a, 0, 0),
            'body': (2 * abs(S(ph)), 0, 6 * c), 'head': (-4 * abs(S(ph)), 0, -6 * c),
            'arm.L': (10 * S(ph), 0, 0), 'arm.R': (-10 * S(ph), 0, 0),
            'tail1': (0, 0, -8 * c), 'tail2': (0, 0, -10 * math.cos(ph - 0.6)), 'tail3': (0, 0, -12 * math.cos(ph - 1.2)),
            'root_loc': (0, 0, -0.04 * abs(S(ph)))}


def attack(f):   # bite: rear back with jaw open (12 f), lunge and snap (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-10 * w + 14 * l, 0, 0), 'head': (-14 * w + 18 * l, 0, 0), 'jaw': (34 * w + 4 * l, 0, 0),
            'leg.L': (8 * w - 16 * l, 0, 0), 'leg.R': (-8 * w + 10 * l, 0, 0),
            'tail1': (10 * w - 10 * l, 0, 0), 'tail2': (6 * w - 8 * l, 0, 0),
            'arm.L': (-20 * w, 0, 0), 'arm.R': (-20 * w, 0, 0),
            'root_loc': (0, 0.08 * w - 0.34 * l, 0)}


def hit(f):   # flinch: head knocked aside, body leans back, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 6 * k), 'head': (-12 * k, 0, -12 * k), 'jaw': (12 * k, 0, 0),
            'tail1': (12 * k, 0, 0), 'tail2': (8 * k, 0, 0), 'root_loc': (0, 0.15 * k, 0)}


def win(f):   # roar: head thrown up, jaw wide, arms flex, tail lash
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 30
    return {'body': (-14 * t, 0, 0), 'head': (-30 * t, 0, 5 * S(ph)), 'jaw': (40 * t * (0.85 + 0.15 * S(ph * 3)), 0, 0),
            'arm.L': (-30 * t, 0, 10 * S(ph * 2)), 'arm.R': (-30 * t, 0, -10 * S(ph * 2)),
            'tail1': (8 * t, 0, 10 * S(ph)), 'tail2': (0, 0, 12 * S(ph - 0.8)), 'tail3': (0, 0, 14 * S(ph - 1.6)),
            'root_loc': (0, 0.06 * t, 0)}


CLIPS = {'Walk': (26, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, 0.2, 1.0), ortho=4.6, shots=[('Attack', 11), ('Win', 30)], loop='Walk', player=9)
