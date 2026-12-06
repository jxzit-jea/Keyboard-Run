# Lion (Beast Evolution official roster, size class Medium, relative size 2.4).
# Built with the lihfolk-stud-voxel box rig (copied from our Wolf, then reshaped).
# Signature traits: big stepped mane (rust outer, orange inner) framing a broad face, cream muzzle and chin,
# heavy shoulders and chest, thick legs with big paws, long thin tail ending in a dark tuft, amber eyes.
# Clips: Idle, Walk (heavy stalk), Attack (paw strike: rear, swipe, recover), Hit (flinch), Win (roar).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Lion'
STUDS = 5.0
# tawny fur in 4 tones with fixed jobs (L2 tops, L1 main, L3 sides, L4 cream muzzle/belly) + mane in 3 tones
PALETTE = dict(L1='d9a35a', L2='e9bb72', L3='bd8743', L4='f4e1b8', M1='b4592c', M2='d47a38', M3='7e3a1d',
               NS='4a2a24', MO='7a2a3a', TE='fffdf5', PD='6e4a30', EY='1d2030', IR='f2a516', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.62), (0, 0.04, 0.90), 'root'),
         ('head', (0, -0.50, 0.94), (0, -0.50, 1.30), 'body'),
         ('jaw', (0, -0.90, 0.90), (0, -1.04, 0.88), 'head'),
         ('tail1', (0, 0.46, 0.80), (0, 0.80, 0.62), 'body'),
         ('tail2', (0, 0.80, 0.62), (0, 1.10, 0.62), 'tail1'),
         ('tail3', (0, 1.10, 0.62), (0, 1.26, 0.80), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.20 * sx, -0.72, 1.28), (0.22 * sx, -0.72, 1.40), 'head'),
              (f'leg.{s}', (0.19 * sx, -0.30, 0.48), (0.19 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.20 * sx, 0.36, 0.48), (0.20 * sx, 0.36, 0.0), 'body')]
HEAD = dict(scale=1.15, pivot=(0, -0.50, 0.94), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: heavy shoulders, deep chest, mane spilling onto the chest
    span(-0.36, 0.40, -0.23, 0.23, 0.38, 0.44, 'L4', 'body')        # belly
    span(-0.46, 0.46, -0.31, 0.31, 0.44, 0.82, 'L1', 'body')        # core
    sym(-0.40, 0.10, 0.31, 0.35, 0.48, 0.80, 'L3', 'body')           # shoulder bulk
    sym(0.14, 0.44, 0.31, 0.34, 0.50, 0.76, 'L3', 'body')            # flank
    span(-0.40, 0.42, -0.26, 0.26, 0.82, 0.88, 'L2', 'body')        # back
    span(-0.30, 0.30, -0.16, 0.16, 0.88, 0.91, 'L2', 'body')        # back cap
    span(-0.62, -0.42, -0.28, 0.28, 0.50, 0.90, 'M1', 'body')       # chest mane
    span(-0.66, -0.60, -0.20, 0.20, 0.54, 0.80, 'M3', 'body')       # chest mane tip
    # legs: thick, big paws, dark toe grooves
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.39, -0.21), (f'hind.{s}', 0.27, 0.45)):
            span(y0, y1, 0.10 * sx, 0.28 * sx, 0.09, 0.48, 'L1', b)
            span(y0 + 0.02, y1 - 0.02, 0.28 * sx, 0.30 * sx, 0.12, 0.42, 'L3', b)
            span(y0 - 0.05, y1 + 0.02, 0.09 * sx, 0.29 * sx, 0.0, 0.09, 'L4', b)   # big paw
            for dx in (0.14, 0.19, 0.24):
                span(y0 - 0.06, y0 - 0.05, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.07, 'PD', b)
        span(0.16, 0.50, 0.32 * sx, 0.37 * sx, 0.48, 0.78, 'L3', f'hind.{s}')   # haunch
    # mane (head bone, scaled with the head): stepped rust ring around a broad face
    span(-0.78, -0.44, -0.40, 0.40, 0.80, 1.40, 'M1', 'head')       # mane core
    sym(-0.76, -0.48, 0.40, 0.46, 0.90, 1.30, 'M2', 'head')          # side lobes
    sym(-0.74, -0.50, 0.46, 0.49, 0.98, 1.20, 'M1', 'head')          # side lobe tips
    span(-0.76, -0.48, -0.30, 0.30, 1.40, 1.46, 'M2', 'head')       # top lobe
    span(-0.74, -0.50, -0.20, 0.20, 1.46, 1.49, 'M1', 'head')
    span(-0.80, -0.50, -0.30, 0.30, 0.72, 0.80, 'M1', 'head')       # chin beard
    span(-0.86, -0.56, -0.18, 0.18, 0.66, 0.72, 'M3', 'head')
    span(-0.785, -0.78, -0.36, 0.36, 0.84, 1.36, 'M2', 'head')      # lighter inner mane rim
    span(-0.44, -0.38, -0.32, 0.32, 0.86, 1.34, 'M1', 'head')       # stepped back of the mane
    span(-0.38, -0.34, -0.22, 0.22, 0.94, 1.24, 'M2', 'head')
    # face
    span(-0.98, -0.62, -0.26, 0.26, 0.88, 1.24, 'L1', 'head')       # skull
    span(-0.92, -0.66, -0.20, 0.20, 1.24, 1.28, 'L2', 'head')       # crown
    span(-1.12, -0.96, -0.17, 0.17, 0.88, 1.04, 'L4', 'head')       # broad cream muzzle
    span(-1.10, -0.96, -0.08, 0.08, 1.04, 1.12, 'L1', 'head')       # nose bridge
    span(-1.15, -1.12, -0.07, 0.07, 0.99, 1.06, 'NS', 'head')       # nose
    for sx in (1, -1):
        span(-1.125, -1.10, 0.06 * sx, 0.09 * sx, 0.84, 0.89, 'TE', 'head')     # fangs
    span(-1.06, -0.92, -0.12, 0.12, 0.83, 0.89, 'L4', 'jaw')        # lower jaw
    span(-1.04, -0.94, -0.08, 0.08, 0.89, 0.895, 'MO', 'jaw')
    for sx in (1, -1):   # amber eyes under a heavy brow
        span(-1.00, -0.98, 0.10 * sx, 0.23 * sx, 1.08, 1.18, 'EY', 'head')
        span(-1.005, -1.00, 0.12 * sx, 0.20 * sx, 1.09, 1.15, 'IR', 'head')
        span(-1.01, -1.005, 0.165 * sx, 0.195 * sx, 1.155, 1.175, 'WH', 'head')
        span(-1.01, -1.005, 0.125 * sx, 0.14 * sx, 1.095, 1.11, 'WH', 'head')
        span(-1.01, -0.98, 0.08 * sx, 0.25 * sx, 1.18, 1.22, 'L3', 'head')
        span(-1.015, -0.98, 0.08 * sx, 0.13 * sx, 1.16, 1.18, 'L3', 'head')
    # ears: small and round, poking out of the mane
    for sx, s in K.sides():
        b = f'ear.{s}'
        span(-0.80, -0.70, 0.14 * sx, 0.28 * sx, 1.26, 1.36, 'L1', b)
        span(-0.80, -0.70, 0.17 * sx, 0.25 * sx, 1.36, 1.40, 'L1', b)
        span(-0.805, -0.80, 0.17 * sx, 0.25 * sx, 1.28, 1.36, 'M3', b)
    # tail: long and thin, dark tuft
    K.limb((0, 0.44, 0.80), (0, 0.82, 0.62), 0.09, 0.09, 'L1', 'tail1')
    K.limb((0, 0.80, 0.62), (0, 1.12, 0.62), 0.08, 0.08, 'L1', 'tail2', extend=0.02)
    K.limb((0, 1.10, 0.62), (0, 1.22, 0.74), 0.075, 0.075, 'L1', 'tail3', extend=0.02)
    K.limb((0, 1.20, 0.72), (0, 1.30, 0.86), 0.17, 0.17, 'M3', 'tail3')


def idle(f):
    ph = TAU * f / 100
    return {'body': (1.5 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 7 * S(TAU * f / 200)),
            'ear.L': (0, 0, 6 * max(0, S(TAU * f / 50) - 0.8) * 5), 'ear.R': (0, 0, 3 * S(ph * 2)),
            'tail1': (0, 0, 8 * S(ph)), 'tail2': (0, 0, 12 * S(ph - 0.6)), 'tail3': (8 * S(ph * 2), 0, 16 * S(ph - 1.2))}


def walk(f):   # heavy stalk: diagonal pairs, shoulder roll, head low and steady
    ph = TAU * f / 22; c = math.cos(ph)
    a = 26 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 2 * c, 3 * S(ph)), 'head': (4 - 2 * abs(S(ph)), -2 * c, -3 * S(ph)),
            'tail1': (-4, 0, 10 * S(ph - 0.8)), 'tail2': (0, 0, 12 * S(ph - 1.4)), 'tail3': (0, 0, 16 * S(ph - 2.0)),
            'root_loc': (0, 0, 0.04 * abs(S(ph)))}


def attack(f):   # paw strike: rear back (10 f), swipe left paw down + bite (8 f), recover (14 f)
    if f < 10: w, l = EASE(f / 10), 0
    elif f < 18: u = (f - 10) / 8; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 12) / 6)) if 12 <= f < 18 else 0
    return {'body': (-16 * w + 8 * l, 0, 0), 'head': (12 * w - 10 * l, 0, 0), 'jaw': (26 * snap + 10 * w, 0, 0),
            'leg.L': (-70 * w + 30 * l, 0, -10 * w), 'leg.R': (-30 * w + 10 * l, 0, 0),
            'hind.L': (14 * w, 0, 0), 'hind.R': (14 * w, 0, 0),
            'tail1': (-15 * l + 10 * w, 0, 0), 'tail2': (-10 * l, 0, 0),
            'root_loc': (0, 0.10 * w - 0.30 * l, 0.18 * w)}


def hit(f):   # flinch: knocked back, head down, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 5 * k), 'head': (14 * k, 0, -8 * k),
            'ear.L': (20 * k, 0, 0), 'ear.R': (20 * k, 0, 0), 'tail1': (20 * k, 0, 0), 'tail2': (10 * k, 0, 0),
            'root_loc': (0, 0.15 * k, 0)}


def win(f):   # roar: chest up, head raised, jaw wide, tail lash
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 40
    return {'body': (-10 * t, 0, 0), 'head': (-22 * t, 0, 4 * S(ph)), 'jaw': (32 * t * (0.8 + 0.2 * S(ph * 3)), 0, 0),
            'leg.L': (-6 * t, 0, 0), 'leg.R': (-6 * t, 0, 0), 'hind.L': (6 * t, 0, 0), 'hind.R': (6 * t, 0, 0),
            'tail1': (-10 * t, 0, 16 * S(ph)), 'tail2': (0, 0, 18 * S(ph - 0.8)), 'tail3': (0, 0, 20 * S(ph - 1.6)),
            'root_loc': (0, 0.04 * t, 0.06 * t)}


CLIPS = {'Walk': (22, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, 0.0, 1.0), ortho=3.8, shots=[('Attack', 10), ('Win', 30)], loop='Walk', player=9)
