# Hamster (Beast Evolution official roster, size class Tiny, relative size 1.0 = the size reference).
# Built with the lihfolk-stud-voxel box rig (copied from our Mouse, then reshaped).
# Signature traits: round chubby loaf body, huge puffy cream cheek pouches, small round ears,
# golden-orange back with white flanks and belly, stub tail, tiny pink paws, dark forehead stripe.
# Clips: Idle, Walk (scurry), Attack (compact bite: windup, lunge, recover), Hit (flinch), Win (hop + cheek puff).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Hamster'
STUDS = 5.0
# golden fur in 4 tones with fixed jobs (H2 tops, H1 main, H3 sides/stripe, H4 cream belly/cheeks) + pink accents
PALETTE = dict(H1='e8a05a', H2='f4bd7f', H3='c97f3e', H4='fbf0dc', PK='ffa3bb', PD='e2738f', IN='f7b6c2',
               NS='ff8aa8', TE='fffdf5', WK='f4f4f4', EY='1d2030', IR='4a2e1e', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE', 'WK')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.02, 0.34), (0, 0.02, 0.60), 'root'),
         ('head', (0, -0.28, 0.44), (0, -0.28, 0.80), 'body'),
         ('jaw', (0, -0.58, 0.40), (0, -0.66, 0.39), 'head'),
         ('tail', (0, 0.34, 0.32), (0, 0.42, 0.30), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.19 * sx, -0.36, 0.78), (0.21 * sx, -0.36, 0.94), 'head'),
              (f'leg.{s}', (0.15 * sx, -0.18, 0.18), (0.15 * sx, -0.18, 0.0), 'body'),
              (f'hind.{s}', (0.19 * sx, 0.20, 0.20), (0.19 * sx, 0.20, 0.0), 'body')]
HEAD = dict(scale=1.35, pivot=(0, -0.28, 0.44), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: round loaf, white flanks and belly, golden back
    span(-0.24, 0.28, -0.22, 0.22, 0.08, 0.14, 'H4', 'body')        # belly
    span(-0.30, 0.32, -0.30, 0.30, 0.14, 0.52, 'H1', 'body')        # core
    sym(-0.26, 0.28, 0.30, 0.33, 0.14, 0.28, 'H4', 'body')           # white lower flank
    sym(-0.22, 0.24, 0.30, 0.33, 0.28, 0.46, 'H3', 'body')           # side step
    span(-0.24, 0.28, -0.25, 0.25, 0.52, 0.58, 'H2', 'body')        # back
    span(-0.14, 0.20, -0.16, 0.16, 0.58, 0.62, 'H2', 'body')        # back cap
    span(0.32, 0.36, -0.22, 0.22, 0.18, 0.46, 'H1', 'body')         # round rump
    span(-0.33, -0.30, -0.20, 0.20, 0.14, 0.36, 'H4', 'body')       # cream chest bib
    span(0.36, 0.42, -0.05, 0.05, 0.28, 0.36, 'PK', 'tail')          # stub tail
    # legs: tiny, pink paws with toe grooves
    for sx, s in K.sides():
        span(-0.24, -0.12, 0.10 * sx, 0.20 * sx, 0.04, 0.18, 'H4', f'leg.{s}')
        span(-0.27, -0.11, 0.09 * sx, 0.21 * sx, 0.0, 0.04, 'PK', f'leg.{s}')
        span(0.14, 0.28, 0.13 * sx, 0.25 * sx, 0.04, 0.20, 'H4', f'hind.{s}')
        span(0.08, 0.29, 0.12 * sx, 0.26 * sx, 0.0, 0.04, 'PK', f'hind.{s}')
        for dx in (0.13, 0.17):
            span(-0.28, -0.27, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.03, 'PD', f'leg.{s}')
        for dx in (0.16, 0.20, 0.24):
            span(0.07, 0.08, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.03, 'PD', f'hind.{s}')
    # head (scaled 1.35 around the neck): round skull, big puffy cheek pouches, short muzzle
    span(-0.58, -0.24, -0.24, 0.24, 0.40, 0.76, 'H1', 'head')       # skull
    span(-0.52, -0.30, -0.18, 0.18, 0.76, 0.80, 'H2', 'head')       # crown
    sym(-0.56, -0.34, 0.24, 0.31, 0.38, 0.60, 'H4', 'head')          # cheek pouches
    sym(-0.52, -0.38, 0.31, 0.34, 0.42, 0.56, 'H4', 'head')          # pouch bulge
    span(-0.66, -0.58, -0.13, 0.13, 0.42, 0.56, 'H4', 'head')       # muzzle
    span(-0.585, -0.58, -0.05, 0.05, 0.60, 0.76, 'H3', 'head')      # forehead stripe
    span(-0.685, -0.66, -0.04, 0.04, 0.51, 0.56, 'NS', 'head')      # nose
    span(-0.665, -0.655, -0.03, 0.03, 0.37, 0.42, 'TE', 'head')     # buck teeth
    span(-0.64, -0.56, -0.09, 0.09, 0.36, 0.42, 'H4', 'jaw')        # lower jaw
    span(-0.62, -0.58, -0.05, 0.05, 0.42, 0.425, 'PK', 'jaw')       # mouth (shows when open)
    for sx in (1, -1):
        span(-0.60, -0.58, 0.08 * sx, 0.20 * sx, 0.58, 0.70, 'EY', 'head')       # big eyes
        span(-0.605, -0.60, 0.10 * sx, 0.17 * sx, 0.59, 0.65, 'IR', 'head')
        span(-0.61, -0.605, 0.145 * sx, 0.19 * sx, 0.665, 0.69, 'WH', 'head')
        span(-0.61, -0.605, 0.105 * sx, 0.125 * sx, 0.60, 0.62, 'WH', 'head')
        span(-0.565, -0.56, 0.25 * sx, 0.30 * sx, 0.50, 0.55, 'PK', 'head')      # blush on the pouch
        for z in (0.47, 0.51):                                                   # whiskers
            span(-0.645, -0.63, 0.12 * sx, 0.32 * sx, z, z + 0.012, 'WK', 'head')
    # ears: small round discs, pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        for z0, z1, hw in ((0.76, 0.80, 0.06), (0.80, 0.88, 0.09), (0.88, 0.92, 0.06)):
            span(-0.40, -0.34, (0.20 - hw) * sx, (0.20 + hw) * sx, z0, z1, 'H3', b)
        span(-0.41, -0.40, 0.13 * sx, 0.27 * sx, 0.80, 0.88, 'IN', b)


def idle(f):
    ph = TAU * f / 90
    sn = max(0, S(TAU * f / 30) - 0.6) * 2.5              # quick sniffs
    return {'body': (2 * S(ph), 0, 0), 'head': (-3 * S(ph + 0.6) - 4 * sn, 0, 8 * S(TAU * f / 180)),
            'ear.L': (0, 0, 6 * S(ph * 2)), 'ear.R': (0, 0, -6 * S(ph * 2 + 1)), 'tail': (0, 0, 15 * S(ph * 3)),
            'root_loc': (0, 0, 0.01 * S(ph))}


def walk(f):   # fast scurry: diagonal pairs, bouncy bob
    ph = TAU * f / 12; c = math.cos(ph)
    a = 34 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 4 * S(ph)), 'head': (-3 * abs(S(ph)), -3 * c, -3 * S(ph)),
            'ear.L': (8 * abs(c), 0, 0), 'ear.R': (8 * abs(c), 0, 0), 'tail': (0, 0, 20 * S(ph)),
            'root_loc': (0, 0, 0.045 * abs(S(ph)))}


def attack(f):   # compact bite: windup back (8 f), lunge + snap (6 f), recover (16 f)
    if f < 8: w, l = EASE(f / 8), 0
    elif f < 14: u = (f - 8) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 14) / 16; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 9) / 6)) if 9 <= f < 15 else 0
    return {'body': (8 * w - 10 * l, 0, 0), 'head': (-12 * w + 14 * l, 0, 0), 'jaw': (32 * snap, 0, 0),
            'leg.L': (12 * w - 34 * l, 0, 0), 'leg.R': (12 * w - 34 * l, 0, 0),
            'hind.L': (-10 * w + 22 * l, 0, 0), 'hind.R': (-10 * w + 22 * l, 0, 0),
            'ear.L': (-20 * w + 10 * l, 0, 0), 'ear.R': (-20 * w + 10 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.24 * l, 0.06 * l)}


def hit(f):   # flinch: knocked back, ears flat, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-10 * k, 0, 5 * k), 'head': (-14 * k, 0, -6 * k),
            'ear.L': (25 * k, 0, 0), 'ear.R': (25 * k, 0, 0), 'root_loc': (0, 0.12 * k, 0)}


def win(f):   # two happy hops, head wiggle
    hop = abs(S(TAU * f / 30))
    ph = TAU * f / 8
    return {'body': (-6 * hop, 0, 0), 'head': (-8 * hop, 8 * S(ph / 2), 0),
            'ear.L': (0, 0, 12 * S(ph)), 'ear.R': (0, 0, -12 * S(ph)),
            'leg.L': (-30 * hop, 0, 0), 'leg.R': (-30 * hop, 0, 0), 'tail': (0, 0, 25 * S(ph)),
            'root_loc': (0, 0, 0.22 * hop)}


# Idle last: the rest views are rendered after baking, so the last clip's end pose must be neutral
CLIPS = {'Walk': (12, walk), 'Attack': (30, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (90, idle)}
PREVIEW = dict(target=(0, 0.0, 0.5), ortho=2.4, shots=[('Attack', 12), ('Win', 7)], loop='Walk', player=9)
