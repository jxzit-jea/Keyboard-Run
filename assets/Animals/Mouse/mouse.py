# Mouse (Beast Evolution tier 1 starter, playable: the player IS the mouse).
# Built with the lihfolk-stud-voxel box rig (copied from the arctic_fox example, then reshaped).
# Signature traits: huge round ears (pink inside), pointy pink-nosed snout with buck teeth and whiskers,
# pear body (rear wider than chest), long thin pink tail, tiny pink paws.
# Clips: Idle, Walk, Attack (quick forward bite: windup, lunge, recover), Hit (flinch), Win (hop + ear wiggle).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Mouse'
STUDS = 5.0
# warm grey fur in 4 tones with fixed jobs (M2 tops, M1 main, M3 sides, M4 cream belly/cheeks) + pink accents
PALETTE = dict(M1='b8aa9d', M2='d4c8bc', M3='9a8d81', M4='efe3d3', PK='ffa3bb', PD='e2738f',
               NS='ff8aa8', TE='fffdf5', WK='f4f4f4', EY='1d2030', IR='6b4632', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE', 'WK')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.40), (0, 0.04, 0.60), 'root'),
         ('head', (0, -0.34, 0.55), (0, -0.34, 0.90), 'body'),
         ('jaw', (0, -0.66, 0.53), (0, -0.82, 0.51), 'head'),
         ('tail1', (0, 0.38, 0.34), (0, 0.68, 0.32), 'body'),
         ('tail2', (0, 0.68, 0.32), (0, 0.96, 0.40), 'tail1'),
         ('tail3', (0, 0.96, 0.40), (0, 1.14, 0.60), 'tail2'),
         ('tail4', (0, 1.14, 0.60), (0, 1.20, 0.84), 'tail3')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.24 * sx, -0.42, 0.86), (0.30 * sx, -0.42, 1.16), 'head'),
              (f'leg.{s}', (0.16 * sx, -0.22, 0.26), (0.16 * sx, -0.22, 0.0), 'body'),
              (f'hind.{s}', (0.19 * sx, 0.24, 0.30), (0.19 * sx, 0.24, 0.0), 'body')]
HEAD = dict(scale=1.4, pivot=(0, -0.34, 0.55), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: pear-shaped loaf, rear wider and taller than the chest
    span(-0.26, 0.34, -0.20, 0.20, 0.16, 0.22, 'M4', 'body')        # belly
    span(-0.32, 0.00, -0.25, 0.25, 0.22, 0.50, 'M1', 'body')        # chest block
    span(0.00, 0.38, -0.30, 0.30, 0.22, 0.56, 'M1', 'body')         # rump block
    sym(-0.26, 0.00, 0.25, 0.28, 0.26, 0.46, 'M3', 'body')           # chest side step
    sym(0.04, 0.34, 0.30, 0.33, 0.26, 0.52, 'M3', 'body')            # rump side step
    span(-0.26, 0.00, -0.19, 0.19, 0.50, 0.55, 'M2', 'body')        # back (front half)
    span(0.00, 0.34, -0.24, 0.24, 0.56, 0.61, 'M2', 'body')         # back (rump)
    span(0.06, 0.28, -0.12, 0.12, 0.61, 0.64, 'M2', 'body')         # back cap
    span(-0.37, -0.32, -0.17, 0.17, 0.24, 0.46, 'M4', 'body')       # cream chest bib
    # legs: tiny, pink paws; hind feet longer (mouse feet)
    for sx, s in K.sides():
        span(-0.28, -0.16, 0.10 * sx, 0.22 * sx, 0.06, 0.28, 'M1', f'leg.{s}')
        span(-0.32, -0.14, 0.09 * sx, 0.23 * sx, 0.0, 0.06, 'PK', f'leg.{s}')
        span(0.18, 0.32, 0.13 * sx, 0.27 * sx, 0.06, 0.32, 'M1', f'hind.{s}')
        span(0.10, 0.34, 0.12 * sx, 0.28 * sx, 0.0, 0.06, 'PK', f'hind.{s}')
        span(0.08, 0.40, 0.33 * sx, 0.37 * sx, 0.26, 0.48, 'M3', f'hind.{s}')   # haunch
        for dx in (0.13, 0.18):                                                   # toe grooves
            span(-0.33, -0.32, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.04, 'PD', f'leg.{s}')
        for dx in (0.16, 0.21, 0.25):
            span(0.09, 0.10, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.04, 'PD', f'hind.{s}')
    # head (scaled 1.4 around the neck): round skull tapering to a pointy snout
    span(-0.44, -0.28, -0.16, 0.16, 0.48, 0.60, 'M1', 'head')       # neck
    span(-0.66, -0.30, -0.24, 0.24, 0.52, 0.84, 'M1', 'head')       # skull
    span(-0.60, -0.36, -0.18, 0.18, 0.84, 0.89, 'M2', 'head')       # crown
    sym(-0.62, -0.46, 0.24, 0.27, 0.54, 0.70, 'M4', 'head')          # cream cheeks (slim, front half only)
    span(-0.80, -0.66, -0.14, 0.14, 0.54, 0.70, 'M1', 'head')       # muzzle
    span(-0.78, -0.66, -0.10, 0.10, 0.70, 0.73, 'M2', 'head')       # muzzle top
    span(-0.88, -0.80, -0.08, 0.08, 0.56, 0.66, 'M4', 'head')       # snout tip
    span(-0.91, -0.88, -0.045, 0.045, 0.60, 0.66, 'NS', 'head')     # nose
    span(-0.875, -0.86, -0.03, 0.03, 0.50, 0.56, 'TE', 'head')      # buck teeth
    span(-0.80, -0.66, -0.09, 0.09, 0.50, 0.54, 'M4', 'jaw')        # lower jaw
    span(-0.78, -0.68, -0.05, 0.05, 0.54, 0.545, 'PK', 'jaw')       # mouth (shows when open)
    for sx in (1, -1):
        span(-0.68, -0.66, 0.11 * sx, 0.23 * sx, 0.71, 0.84, 'EY', 'head')       # big eyes, above the muzzle
        span(-0.685, -0.68, 0.13 * sx, 0.20 * sx, 0.72, 0.78, 'IR', 'head')
        span(-0.69, -0.685, 0.165 * sx, 0.215 * sx, 0.80, 0.83, 'WH', 'head')
        span(-0.69, -0.685, 0.135 * sx, 0.155 * sx, 0.735, 0.755, 'WH', 'head')
        span(-0.625, -0.62, 0.240 * sx, 0.268 * sx, 0.60, 0.65, 'PK', 'head')     # blush on the cheek
        for z in (0.600, 0.645):                                                 # whiskers
            span(-0.76, -0.745, 0.14 * sx, 0.34 * sx, z, z + 0.012, 'WK', 'head')
    # ears: big round discs facing forward, pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        for z0, z1, hw in ((0.86, 0.90, 0.08), (0.90, 0.95, 0.14), (0.95, 1.10, 0.17), (1.10, 1.15, 0.14), (1.15, 1.19, 0.08)):
            span(-0.46, -0.40, (0.30 - hw) * sx, (0.30 + hw) * sx, z0, z1, 'M2' if z0 >= 1.10 else 'M1', b)
        for z0, z1, hw in ((0.91, 0.95, 0.09), (0.95, 1.09, 0.12), (1.09, 1.14, 0.09)):
            span(-0.47, -0.46, (0.30 - hw) * sx, (0.30 + hw) * sx, z0, z1, 'PK', b)
    # tail: long, thin, pink, curling up at the end
    K.limb((0, 0.36, 0.34), (0, 0.70, 0.32), 0.06, 0.06, 'PK', 'tail1')
    K.limb((0, 0.68, 0.32), (0, 0.98, 0.40), 0.055, 0.055, 'PK', 'tail2', extend=0.02)
    K.limb((0, 0.96, 0.40), (0, 1.15, 0.61), 0.05, 0.05, 'PK', 'tail3', extend=0.02)
    K.limb((0, 1.14, 0.60), (0, 1.20, 0.86), 0.045, 0.045, 'PD', 'tail4', extend=0.02)


def idle(f):
    ph = TAU * f / 90
    sn = max(0, S(TAU * f / 30) - 0.6) * 2.5              # quick sniffs
    return {'body': (2 * S(ph), 0, 0), 'head': (-3 * S(ph + 0.6) - 4 * sn, 0, 8 * S(TAU * f / 180)),
            'ear.L': (0, 0, 6 * S(ph * 2)), 'ear.R': (0, 0, -6 * S(ph * 2 + 1)),
            'tail1': (0, 0, 10 * S(ph)), 'tail2': (0, 0, 14 * S(ph - 0.6)), 'tail3': (0, 0, 18 * S(ph - 1.2)), 'tail4': (0, 0, 20 * S(ph - 1.8))}


def walk(f):   # fast scurry: diagonal pairs, quick bob, tail swings late
    ph = TAU * f / 14; c = math.cos(ph)
    a = 32 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 3 * S(ph)), 'head': (-3 * abs(S(ph)), -3 * c, -3 * S(ph)),
            'ear.L': (6 * abs(c), 0, 0), 'ear.R': (6 * abs(c), 0, 0),
            'tail1': (6, 0, 12 * S(ph - 0.8)), 'tail2': (0, 0, 16 * S(ph - 1.4)), 'tail3': (0, 0, 18 * S(ph - 2.0)), 'tail4': (0, 0, 20 * S(ph - 2.6)),
            'root_loc': (0, 0, 0.035 * abs(S(ph)))}


def attack(f):   # bite: windup back (8 f), lunge + snap (6 f), recover (16 f)
    if f < 8: w, l = EASE(f / 8), 0
    elif f < 14: u = (f - 8) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 14) / 16; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 9) / 6)) if 9 <= f < 15 else 0
    return {'body': (6 * w - 8 * l, 0, 0), 'head': (-10 * w + 12 * l, 0, 0), 'jaw': (30 * snap, 0, 0),
            'leg.L': (10 * w - 30 * l, 0, 0), 'leg.R': (10 * w - 30 * l, 0, 0),
            'hind.L': (-10 * w + 20 * l, 0, 0), 'hind.R': (-10 * w + 20 * l, 0, 0),
            'ear.L': (-20 * w + 10 * l, 0, 0), 'ear.R': (-20 * w + 10 * l, 0, 0),
            'tail1': (-15 * l, 0, 0), 'tail2': (-12 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.22 * l, 0.05 * l)}


def hit(f):   # flinch: knocked back, ears flat, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-10 * k, 0, 4 * k), 'head': (-14 * k, 0, -6 * k),
            'ear.L': (25 * k, 0, 0), 'ear.R': (25 * k, 0, 0), 'tail1': (15 * k, 0, 0),
            'root_loc': (0, 0.12 * k, 0)}


def win(f):   # two happy hops, ear wiggle, tail whirl
    hop = abs(S(TAU * f / 30))
    ph = TAU * f / 8
    return {'body': (-6 * hop, 0, 0), 'head': (-8 * hop, 8 * S(ph / 2), 0),
            'ear.L': (0, 0, 12 * S(ph)), 'ear.R': (0, 0, -12 * S(ph)),
            'leg.L': (-25 * hop, 0, 0), 'leg.R': (-25 * hop, 0, 0),
            'tail1': (-10, 0, 20 * S(ph)), 'tail2': (0, 0, 24 * S(ph - 0.8)), 'tail3': (0, 0, 28 * S(ph - 1.6)), 'tail4': (0, 0, 30 * S(ph - 2.4)),
            'root_loc': (0, 0, 0.25 * hop)}


CLIPS = {'Idle': (90, idle), 'Walk': (14, walk), 'Attack': (30, attack), 'Hit': (20, hit), 'Win': (60, win)}
PREVIEW = dict(target=(0, 0.0, 0.75), ortho=3.0, shots=[('Attack', 12), ('Win', 7)], loop='Walk', player=9)
