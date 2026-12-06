# Penguin (Beast Evolution official roster, size class Small, relative size 1.2).
# Built with the lihfolk-stud-voxel box rig (our Hamster/Lion standard; original design).
# Signature traits: upright stepped egg body, slate-navy back and head, big white belly, golden neck patches,
# short orange beak and feet, stiff flippers held out, determined brow. Front limbs are `fore.*` so
# training props grip the flippers.
# Clips: Idle, Walk (waddle), Attack (flipper slap + peck), Hit (flinch), Win (hop + flap).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Penguin'
STUDS = 5.0
# navy in 4 tones with fixed jobs (N2 tops, N1 main, N3 sides, N4 underside) + white belly, gold patch, orange beak
PALETTE = dict(N1='3e5788', N2='5c77ab', N3='334875', N4='283a5e', W1='f6f8fc', W2='d9e0ee',
               GO='ffc23a', GD='e89a1c', OR='ff8a1f', OD='d9600c', EY='171a2c', IR='3b6fd8', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0, 0.40), (0, 0, 0.86), 'root'),
         ('head', (0, -0.04, 0.88), (0, -0.04, 1.30), 'body'),
         ('tail', (0, 0.40, 0.22), (0, 0.56, 0.18), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'fore.{s}', (0.42 * sx, -0.02, 0.78), (0.58 * sx, -0.02, 0.34), 'body'),
              (f'leg.{s}', (0.18 * sx, -0.06, 0.14), (0.18 * sx, -0.06, 0.0), 'root')]
HEAD = dict(scale=1.25, pivot=(0, -0.04, 0.88), bones=('head',))


def build(K):
    span, sym = K.span, K.sym
    # body: stepped egg, wide at the bottom, white belly plate stepping out at the front
    span(-0.30, 0.30, -0.32, 0.32, 0.10, 0.16, 'N4', 'body')        # underside
    span(-0.38, 0.38, -0.42, 0.42, 0.16, 0.60, 'N1', 'body')        # lower core
    span(-0.34, 0.36, -0.36, 0.36, 0.60, 0.84, 'N1', 'body')        # upper core
    sym(-0.28, 0.30, 0.42, 0.47, 0.22, 0.56, 'N3', 'body')           # side step
    span(-0.30, 0.32, -0.34, 0.34, 0.84, 0.90, 'N2', 'body')        # shoulders
    span(0.38, 0.44, -0.30, 0.30, 0.22, 0.78, 'N3', 'body')         # back curve
    span(-0.44, -0.38, -0.34, 0.34, 0.20, 0.62, 'W1', 'body')       # belly plate
    span(-0.44, -0.34, -0.28, 0.28, 0.62, 0.84, 'W1', 'body')
    span(-0.50, -0.44, -0.26, 0.26, 0.26, 0.64, 'W1', 'body')       # belly bulge
    span(-0.53, -0.50, -0.16, 0.16, 0.34, 0.56, 'W1', 'body')
    span(-0.50, -0.38, -0.26, 0.26, 0.16, 0.22, 'W2', 'body')       # belly shade underneath
    span(0.44, 0.56, -0.12, 0.12, 0.14, 0.28, 'N4', 'tail')          # tail stub
    # flippers: stiff, stepped wider at the elbow, darker edge
    for sx, s in K.sides():
        b = f'fore.{s}'
        span(-0.16, 0.14, 0.42 * sx, 0.52 * sx, 0.56, 0.82, 'N1', b)
        span(-0.14, 0.12, 0.47 * sx, 0.57 * sx, 0.38, 0.56, 'N1', b)
        span(-0.10, 0.08, 0.51 * sx, 0.60 * sx, 0.28, 0.38, 'N3', b)
        span(-0.14, 0.10, 0.42 * sx, 0.50 * sx, 0.82, 0.86, 'N2', b)
        span(-0.165, -0.14, 0.44 * sx, 0.56 * sx, 0.40, 0.80, 'W2', b)  # pale leading edge
    # head: round stepped dome, golden neck patches, white face, small beak
    span(-0.32, 0.26, -0.32, 0.32, 0.88, 1.34, 'N1', 'head')        # skull
    sym(-0.26, 0.20, 0.32, 0.36, 0.94, 1.28, 'N3', 'head')           # cheek step
    span(-0.26, 0.20, -0.26, 0.26, 1.34, 1.40, 'N2', 'head')        # crown
    span(-0.16, 0.10, -0.16, 0.16, 1.40, 1.43, 'N2', 'head')
    span(-0.35, -0.32, -0.24, 0.24, 0.92, 1.12, 'W1', 'head')       # white chin/face
    span(-0.35, -0.32, -0.16, 0.16, 1.12, 1.18, 'W1', 'head')
    for sx in (1, -1):
        span(-0.22, 0.08, 0.36 * sx, 0.38 * sx, 0.94, 1.16, 'GO', 'head')    # golden neck patch
        span(-0.16, 0.04, 0.36 * sx, 0.38 * sx, 1.16, 1.22, 'GD', 'head')
        span(-0.34, -0.22, 0.30 * sx, 0.37 * sx, 0.90, 1.00, 'GO', 'head')
        # eyes: dark block, blue iris, shines, under a stern brow
        span(-0.36, -0.32, 0.08 * sx, 0.22 * sx, 1.16, 1.30, 'EY', 'head')
        span(-0.365, -0.36, 0.11 * sx, 0.19 * sx, 1.17, 1.24, 'IR', 'head')
        span(-0.37, -0.365, 0.15 * sx, 0.19 * sx, 1.25, 1.29, 'WH', 'head')
        span(-0.37, -0.365, 0.11 * sx, 0.13 * sx, 1.18, 1.20, 'WH', 'head')
        span(-0.37, -0.32, 0.06 * sx, 0.24 * sx, 1.30, 1.34, 'N3', 'head')   # brow
        span(-0.375, -0.32, 0.06 * sx, 0.11 * sx, 1.28, 1.30, 'N3', 'head')
    span(-0.48, -0.32, -0.08, 0.08, 1.06, 1.14, 'OR', 'head')       # beak
    span(-0.52, -0.48, -0.05, 0.05, 1.07, 1.12, 'OR', 'head')
    span(-0.47, -0.32, -0.06, 0.06, 1.03, 1.06, 'OD', 'head')
    # legs + feet
    for sx, s in K.sides():
        b = f'leg.{s}'
        span(-0.12, -0.02, 0.13 * sx, 0.23 * sx, 0.05, 0.12, 'OD', b)
        span(-0.28, 0.02, 0.07 * sx, 0.29 * sx, 0.0, 0.05, 'OR', b)
        for dx in (0.10, 0.18, 0.26):
            span(-0.36, -0.28, (dx - 0.035) * sx, (dx + 0.035) * sx, 0.0, 0.05, 'OR', b)


def idle(f):
    ph = TAU * f / 90
    return {'body': (1.5 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 10 * S(TAU * f / 180)),
            'tail': (0, 0, 8 * S(2 * ph)), 'fore.L': (0, -10 - 4 * S(ph), 0), 'fore.R': (0, 10 + 4 * S(ph), 0)}


def walk(f):   # waddle: side roll on the body, stiff steps, flippers out for balance
    ph = TAU * f / 22; c = math.cos(ph)
    return {'body': (2, 10 * S(ph), 5 * c), 'head': (-3 * abs(S(ph)), -6 * S(ph), -4 * c),
            'leg.L': (-24 * S(ph), 0, 0), 'leg.R': (24 * S(ph), 0, 0), 'tail': (6, 0, -14 * S(ph)),
            'fore.L': (0, -20 - 8 * S(2 * ph), 0), 'fore.R': (0, 20 + 8 * S(2 * ph), 0),
            'root_loc': (0, 0, 0.03 * abs(S(ph)))}


def attack(f):   # windup flippers back (10 f), lunge: right flipper slap + beak peck (8 f), recover (14 f)
    if f < 10: w, l = EASE(f / 10), 0
    elif f < 18: u = (f - 10) / 8; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-10 * w + 22 * l, 0, 14 * w - 10 * l), 'head': (-8 * w + 16 * l, 0, 0),
            'fore.R': (40 * w - 70 * l, 30 * w + 10 * l, 0), 'fore.L': (20 * w, -30 * w, 0),
            'leg.L': (-10 * l, 0, 0), 'leg.R': (14 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.22 * l, 0.04 * l)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-12 * k, 6 * k, 0), 'head': (-10 * k, 0, -10 * k),
            'fore.L': (0, -40 * k, 0), 'fore.R': (0, 40 * k, 0), 'root_loc': (0, 0.12 * k, 0)}


def win(f):   # hop and flap
    w = S(TAU * f / 12)
    hop = max(0, S(TAU * f / 30))
    return {'fore.L': (0, -20 - 50 * (w + 1) / 2, 0), 'fore.R': (0, 20 + 50 * (w + 1) / 2, 0),
            'body': (-6, 0, 0), 'head': (-14, 0, 8 * S(TAU * f / 30)), 'leg.L': (-10 * hop, 0, 0), 'leg.R': (-10 * hop, 0, 0),
            'root_loc': (0, 0, 0.16 * hop)}


CLIPS = {'Walk': (22, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (90, idle)}
PREVIEW = dict(target=(0, -0.1, 0.8), ortho=2.6, shots=[('Attack', 15), ('Win', 3)], loop='Walk', player=9)
