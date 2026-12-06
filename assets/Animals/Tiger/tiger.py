# Tiger (Beast Evolution official roster, size class Medium, relative size 2.5).
# Built with the lihfolk-stud-voxel box rig (Lion rig, reshaped; original design).
# Signature traits: long muscular body, bold black stripes over orange, white cheek ruffs, belly and
# eye patches, broad head with a heavy brow, thick legs, long striped tail with a black tip.
# Clips: Idle, Walk (prowl), Attack (rearing double swipe), Hit (flinch), Win (roar).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Tiger'
STUDS = 5.0
# orange fur in 4 tones (O2 tops, O1 main, O3 sides, W1 white belly/cheeks) + black stripes ST
PALETTE = dict(O1='e8822e', O2='f49a45', O3='c96a20', W1='f8f1e4', W2='e2d6c2', ST='241c1a', NS='d97a8a',
               MO='7a2a3a', TE='fffdf5', EY='1d2030', IR='9bd23a', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.60), (0, 0.04, 0.88), 'root'),
         ('head', (0, -0.58, 0.90), (0, -0.58, 1.22), 'body'),
         ('jaw', (0, -0.94, 0.86), (0, -1.06, 0.84), 'head'),
         ('tail1', (0, 0.58, 0.80), (0, 0.94, 0.62), 'body'),
         ('tail2', (0, 0.94, 0.62), (0, 1.28, 0.56), 'tail1'),
         ('tail3', (0, 1.28, 0.56), (0, 1.50, 0.68), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.19 * sx, -0.68, 1.22), (0.21 * sx, -0.68, 1.34), 'head'),
              (f'leg.{s}', (0.19 * sx, -0.34, 0.48), (0.19 * sx, -0.34, 0.0), 'body'),
              (f'hind.{s}', (0.19 * sx, 0.44, 0.48), (0.19 * sx, 0.44, 0.0), 'body')]
HEAD = dict(scale=1.18, pivot=(0, -0.58, 0.90), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: long, muscular shoulders, white belly
    span(-0.46, 0.56, -0.26, 0.26, 0.44, 0.84, 'O1', 'body')        # core
    span(-0.42, 0.50, -0.20, 0.20, 0.38, 0.44, 'W1', 'body')        # belly
    sym(-0.44, 0.04, 0.26, 0.30, 0.48, 0.80, 'O3', 'body')           # shoulder bulk
    sym(0.20, 0.54, 0.26, 0.29, 0.50, 0.78, 'O3', 'body')            # flank
    span(-0.42, 0.52, -0.21, 0.21, 0.84, 0.89, 'O2', 'body')        # back
    span(-0.54, -0.46, -0.20, 0.20, 0.46, 0.80, 'W1', 'body')       # chest
    for y in (-0.36, -0.20, -0.04, 0.12, 0.28, 0.42):                # stripes: over the back and down the sides
        span(y, y + 0.06, -0.215, 0.215, 0.89, 0.895, 'ST', 'body')
        sym(y + 0.02, y + 0.07, 0.29 if y < 0.04 else 0.29, 0.305, 0.58, 0.82, 'ST', 'body')
    # legs: thick, white paws, stripes on the upper legs
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.42, -0.26), (f'hind.{s}', 0.36, 0.52)):
            span(y0, y1, 0.11 * sx, 0.27 * sx, 0.08, 0.48, 'O1', b)
            span(y0 + 0.02, y1 - 0.02, 0.27 * sx, 0.29 * sx, 0.12, 0.42, 'O3', b)
            span(y0 - 0.05, y1 + 0.02, 0.10 * sx, 0.28 * sx, 0.0, 0.08, 'W1', b)
            span(y0 + 0.02, y1 - 0.02, 0.285 * sx, 0.30 * sx, 0.30, 0.34, 'ST', b)
            span(y0 + 0.02, y1 - 0.02, 0.285 * sx, 0.30 * sx, 0.20, 0.23, 'ST', b)
        span(0.26, 0.58, 0.29 * sx, 0.33 * sx, 0.46, 0.76, 'O3', f'hind.{s}')     # haunch
        span(0.36, 0.42, 0.33 * sx, 0.335 * sx, 0.50, 0.72, 'ST', f'hind.{s}')
    # head: broad, white cheek ruffs, heavy brow, forehead stripes
    span(-0.96, -0.60, -0.24, 0.24, 0.86, 1.22, 'O1', 'head')       # skull
    span(-0.90, -0.64, -0.18, 0.18, 1.22, 1.26, 'O2', 'head')       # crown
    sym(-0.84, -0.60, 0.24, 0.34, 0.84, 1.08, 'W1', 'head')          # cheek ruffs
    sym(-0.80, -0.64, 0.34, 0.38, 0.88, 1.02, 'W2', 'head')
    span(-1.10, -0.94, -0.15, 0.15, 0.86, 1.02, 'W1', 'head')       # muzzle
    span(-1.08, -0.94, -0.07, 0.07, 1.02, 1.10, 'O1', 'head')       # nose bridge
    span(-1.13, -1.10, -0.06, 0.06, 0.97, 1.03, 'NS', 'head')       # pink nose
    for y in (-0.88, -0.78, -0.68):                                  # forehead stripes
        span(y, y + 0.04, -0.10, 0.10, 1.26, 1.265, 'ST', 'head')
    for sx in (1, -1):
        span(-0.98, -0.96, 0.09 * sx, 0.21 * sx, 1.06, 1.15, 'EY', 'head')
        span(-0.985, -0.98, 0.11 * sx, 0.18 * sx, 1.07, 1.12, 'IR', 'head')
        span(-0.99, -0.985, 0.15 * sx, 0.18 * sx, 1.125, 1.145, 'WH', 'head')
        span(-0.985, -0.96, 0.07 * sx, 0.23 * sx, 1.15, 1.19, 'W1', 'head')      # white brow patch
        span(-0.99, -0.96, 0.08 * sx, 0.12 * sx, 1.13, 1.15, 'O3', 'head')
        span(-0.965, -0.96, 0.21 * sx, 0.24 * sx, 0.96, 1.12, 'ST', 'head')      # cheek stripe
        span(-1.105, -1.08, 0.05 * sx, 0.08 * sx, 0.82, 0.87, 'TE', 'head')      # fangs
    span(-1.04, -0.90, -0.11, 0.11, 0.81, 0.87, 'W1', 'jaw')
    span(-1.02, -0.92, -0.07, 0.07, 0.87, 0.875, 'MO', 'jaw')
    for sx, s in K.sides():   # ears: rounded, white spot on the back
        b = f'ear.{s}'
        span(-0.74, -0.64, 0.12 * sx, 0.26 * sx, 1.22, 1.32, 'O1', b)
        span(-0.74, -0.64, 0.15 * sx, 0.23 * sx, 1.32, 1.36, 'O1', b)
        span(-0.745, -0.74, 0.15 * sx, 0.23 * sx, 1.24, 1.32, 'W1', b)
        span(-0.64, -0.635, 0.15 * sx, 0.23 * sx, 1.24, 1.34, 'ST', b)
    # tail: long, striped, black tip
    K.limb((0, 0.56, 0.80), (0, 0.96, 0.62), 0.10, 0.10, 'O1', 'tail1')
    K.limb((0, 0.94, 0.62), (0, 1.30, 0.56), 0.09, 0.09, 'O1', 'tail2', extend=0.02)
    K.limb((0, 1.28, 0.56), (0, 1.50, 0.68), 0.085, 0.085, 'O1', 'tail3', extend=0.02)
    for a, c, bone in (((0, 0.74, 0.72), (0, 0.78, 0.70), 'tail1'), ((0, 1.04, 0.60), (0, 1.08, 0.59), 'tail2'),
                       ((0, 1.18, 0.575), (0, 1.22, 0.57), 'tail2'), ((0, 1.36, 0.60), (0, 1.40, 0.62), 'tail3')):
        K.limb(a, c, 0.11, 0.11, 'ST', bone)
    K.limb((0, 1.44, 0.65), (0, 1.54, 0.71), 0.10, 0.10, 'ST', 'tail3')


def idle(f):
    ph = TAU * f / 100
    return {'body': (1.5 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 8 * S(TAU * f / 200)),
            'ear.L': (0, 0, 6 * max(0, S(TAU * f / 50) - 0.8) * 5), 'ear.R': (0, 0, 3 * S(ph * 2)),
            'tail1': (0, 0, 8 * S(ph)), 'tail2': (0, 0, 12 * S(ph - 0.6)), 'tail3': (8 * S(ph * 2), 0, 16 * S(ph - 1.2))}


def walk(f):   # prowl: low shoulders, diagonal pairs, swinging tail
    ph = TAU * f / 22; c = math.cos(ph)
    a = 27 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 2 * c, 3 * S(ph)), 'head': (5 - 2 * abs(S(ph)), -2 * c, -3 * S(ph)),
            'tail1': (-4, 0, 10 * S(ph - 0.8)), 'tail2': (0, 0, 12 * S(ph - 1.4)), 'tail3': (0, 0, 16 * S(ph - 2.0)),
            'root_loc': (0, 0, 0.04 * abs(S(ph)))}


def attack(f):   # rear up (10 f), double paw swipe down + bite (8 f), recover (14 f)
    if f < 10: w, l = EASE(f / 10), 0
    elif f < 18: u = (f - 10) / 8; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 12) / 6)) if 12 <= f < 18 else 0
    return {'body': (-24 * w + 10 * l, 0, 0), 'head': (16 * w - 12 * l, 0, 0), 'jaw': (28 * snap + 12 * w, 0, 0),
            'leg.L': (-80 * w + 30 * l, 0, -12 * w), 'leg.R': (-80 * w + 30 * l, 0, 12 * w),
            'hind.L': (20 * w, 0, 0), 'hind.R': (20 * w, 0, 0), 'tail1': (14 * w - 12 * l, 0, 0),
            'root_loc': (0, 0.12 * w - 0.32 * l, 0.22 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 5 * k), 'head': (14 * k, 0, -8 * k), 'ear.L': (20 * k, 0, 0), 'ear.R': (20 * k, 0, 0),
            'tail1': (20 * k, 0, 0), 'tail2': (10 * k, 0, 0), 'root_loc': (0, 0.15 * k, 0)}


def win(f):   # roar: chest up, head raised, jaw wide, tail lash
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 40
    return {'body': (-10 * t, 0, 0), 'head': (-22 * t, 0, 4 * S(ph)), 'jaw': (32 * t * (0.8 + 0.2 * S(ph * 3)), 0, 0),
            'leg.L': (-6 * t, 0, 0), 'leg.R': (-6 * t, 0, 0), 'hind.L': (6 * t, 0, 0), 'hind.R': (6 * t, 0, 0),
            'tail1': (-10 * t, 0, 16 * S(ph)), 'tail2': (0, 0, 18 * S(ph - 0.8)), 'tail3': (0, 0, 20 * S(ph - 1.6)),
            'root_loc': (0, 0.04 * t, 0.06 * t)}


CLIPS = {'Walk': (22, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, 0.1, 0.9), ortho=3.8, shots=[('Attack', 10), ('Win', 30)], loop='Walk', player=9)
