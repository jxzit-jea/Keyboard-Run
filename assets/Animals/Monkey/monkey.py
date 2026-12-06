# Monkey (Beast Evolution official roster, size class Small, relative size 1.6).
# Built with the lihfolk-stud-voxel box rig (our Hamster/Lion standard; original design).
# Signature traits: brown fur, big tan heart-shaped face mask, large round ears, long arms reaching the
# ground (knuckle stance), short legs, long curled tail, cheeky grin. Front limbs are `fore.*`.
# Clips: Idle, Walk (knuckle hop), Attack (overhead double-fist smash), Hit (flinch), Win (chest drum + hop).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Monkey'
STUDS = 5.0
# brown fur in 4 tones (B2 tops, B1 main, B3 sides, B4 dark hands/feet) + tan face/belly in 2 tones
PALETTE = dict(B1='8a5a36', B2='a87447', B3='6e4428', B4='4f3020', F1='f0c999', F2='d9aa76', PK='e98f8f',
               MO='5a2028', TE='fffdf5', EY='1d2030', IR='5a3a1a', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.06, 0.44), (0, 0.0, 0.96), 'root'),
         ('head', (0, -0.08, 0.98), (0, -0.08, 1.36), 'body'),
         ('jaw', (0, -0.40, 1.04), (0, -0.48, 1.02), 'head'),
         ('tail1', (0, 0.30, 0.46), (0, 0.62, 0.62), 'body'),
         ('tail2', (0, 0.62, 0.62), (0, 0.70, 0.96), 'tail1')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.34 * sx, -0.08, 1.20), (0.44 * sx, -0.08, 1.24), 'head'),
              (f'fore.{s}', (0.36 * sx, -0.10, 0.88), (0.40 * sx, -0.22, 0.0), 'body'),
              (f'leg.{s}', (0.18 * sx, 0.10, 0.44), (0.18 * sx, 0.10, 0.0), 'body')]
HEAD = dict(scale=1.3, pivot=(0, -0.08, 0.98), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # torso: pear shape, leaning forward, tan belly
    span(-0.22, 0.26, -0.22, 0.22, 0.40, 0.70, 'B1', 'body')        # hips
    span(-0.24, 0.20, -0.30, 0.30, 0.70, 0.96, 'B1', 'body')        # chest
    sym(-0.18, 0.16, 0.30, 0.33, 0.72, 0.94, 'B3', 'body')           # side step
    span(-0.18, 0.16, -0.24, 0.24, 0.96, 1.00, 'B2', 'body')        # shoulders
    span(0.20, 0.28, -0.22, 0.22, 0.72, 0.94, 'B2', 'body')         # back
    span(-0.27, -0.22, -0.18, 0.18, 0.46, 0.86, 'F1', 'body')       # belly
    # arms: long, angled out from the shoulders, big dark fists on the ground
    for sx, s in K.sides():
        b = f'fore.{s}'
        span(-0.18, 0.02, 0.31 * sx, 0.44 * sx, 0.58, 0.96, 'B1', b)   # upper arm
        span(-0.16, 0.00, 0.44 * sx, 0.46 * sx, 0.62, 0.92, 'B3', b)
        span(-0.24, -0.06, 0.38 * sx, 0.52 * sx, 0.14, 0.58, 'B2', b)  # forearm (lighter: reads apart from the legs)
        span(-0.22, -0.08, 0.52 * sx, 0.54 * sx, 0.18, 0.54, 'B3', b)
        span(-0.32, -0.04, 0.36 * sx, 0.56 * sx, 0.0, 0.14, 'B4', b)   # fist
        span(-0.33, -0.32, 0.38 * sx, 0.54 * sx, 0.02, 0.12, 'F2', b)  # knuckles
    # legs: short and bent (crouch), wide dark feet turned out
    for sx, s in K.sides():
        b = f'leg.{s}'
        span(-0.06, 0.20, 0.08 * sx, 0.26 * sx, 0.28, 0.46, 'B1', b)   # thigh
        span(0.02, 0.20, 0.10 * sx, 0.26 * sx, 0.08, 0.28, 'B3', b)    # shin
        span(-0.20, 0.22, 0.08 * sx, 0.30 * sx, 0.0, 0.08, 'B4', b)    # foot
    # head: round brown skull, heart-shaped tan face, muzzle, grin, big ears
    span(-0.34, 0.20, -0.30, 0.30, 0.98, 1.42, 'B1', 'head')        # skull
    sym(-0.28, 0.14, 0.30, 0.33, 1.02, 1.38, 'B3', 'head')           # side step
    span(-0.28, 0.14, -0.24, 0.24, 1.42, 1.48, 'B2', 'head')        # crown
    span(-0.14, 0.02, -0.06, 0.06, 1.48, 1.52, 'B2', 'head')        # little tuft
    span(-0.37, -0.34, -0.26, 0.26, 1.00, 1.30, 'F1', 'head')       # face mask
    sym(-0.37, -0.34, 0.04, 0.24, 1.30, 1.38, 'F1', 'head')          # heart lobes
    span(-0.48, -0.34, -0.18, 0.18, 1.04, 1.16, 'F1', 'head')       # muzzle
    span(-0.49, -0.48, -0.06, 0.06, 1.12, 1.15, 'F2', 'head')       # nostrils area
    span(-0.485, -0.47, -0.12, 0.12, 1.06, 1.08, 'MO', 'head')      # grin line
    span(-0.486, -0.47, -0.08, 0.08, 1.075, 1.09, 'TE', 'head')     # teeth
    for sx in (1, -1):
        span(-0.38, -0.35, 0.06 * sx, 0.19 * sx, 1.18, 1.30, 'EY', 'head')
        span(-0.385, -0.38, 0.08 * sx, 0.16 * sx, 1.19, 1.26, 'IR', 'head')
        span(-0.39, -0.385, 0.12 * sx, 0.16 * sx, 1.26, 1.29, 'WH', 'head')
        span(-0.39, -0.385, 0.08 * sx, 0.10 * sx, 1.19, 1.21, 'WH', 'head')
        span(-0.38, -0.35, 0.04 * sx, 0.21 * sx, 1.30, 1.33, 'F2', 'head')    # brow
        span(-0.375, -0.36, 0.18 * sx, 0.24 * sx, 1.10, 1.14, 'PK', 'head')   # blush
    span(-0.52, -0.36, -0.14, 0.14, 1.00, 1.04, 'F2', 'jaw')        # chin
    # ears: big round, pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        span(-0.14, 0.00, 0.33 * sx, 0.40 * sx, 1.08, 1.34, 'B1', b)
        span(-0.12, -0.02, 0.40 * sx, 0.46 * sx, 1.12, 1.30, 'B1', b)
        span(-0.145, -0.14, 0.36 * sx, 0.44 * sx, 1.14, 1.28, 'PK', b)
    # tail: long, curled up at the tip
    K.limb((0, 0.28, 0.46), (0, 0.64, 0.62), 0.08, 0.08, 'B1', 'tail1')
    K.limb((0, 0.62, 0.62), (0, 0.70, 0.96), 0.07, 0.07, 'B1', 'tail2', extend=0.02)
    K.limb((0, 0.70, 0.94), (0, 0.60, 1.06), 0.07, 0.07, 'B3', 'tail2')


def idle(f):
    ph = TAU * f / 90
    return {'body': (2 * S(ph), 0, 0), 'head': (-3 * S(ph + 0.6), 0, 14 * S(TAU * f / 180)),
            'ear.L': (0, 0, 6 * S(ph * 2)), 'ear.R': (0, 0, -6 * S(ph * 2)),
            'fore.L': (3 * S(ph), 0, 0), 'fore.R': (-3 * S(ph), 0, 0),
            'tail1': (0, 0, 10 * S(ph)), 'tail2': (12 * S(ph - 0.7), 0, 0)}


def walk(f):   # knuckle walk: arms swing as a pair, legs as a pair, small hop
    ph = TAU * f / 20; c = math.cos(ph)
    a = 26 * S(ph)
    return {'fore.L': (-a, 0, 0), 'fore.R': (-a * 0.8, 0, 0), 'leg.L': (a, 0, 0), 'leg.R': (a * 0.8, 0, 0),
            'body': (4 * S(ph), 0, 4 * c), 'head': (-4 * S(ph), 0, -4 * c),
            'tail1': (6 * S(ph), 0, 0), 'tail2': (10 * S(ph - 0.8), 0, 0),
            'root_loc': (0, 0, 0.05 * abs(S(ph)))}


def attack(f):   # rise up with both fists overhead (12 f), slam down (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-26 * w + 20 * l, 0, 0), 'head': (10 * w - 10 * l, 0, 0), 'jaw': (14 * w, 0, 0),
            'fore.L': (-150 * w - 20 * l, 0, -10 * w), 'fore.R': (-150 * w - 20 * l, 0, 10 * w),
            'leg.L': (16 * w, 0, 0), 'leg.R': (16 * w, 0, 0), 'tail1': (14 * w, 0, 0),
            'root_loc': (0, 0.06 * w - 0.20 * l, 0.12 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-10 * k, 0, 8 * k), 'head': (-12 * k, 0, -12 * k), 'jaw': (14 * k, 0, 0),
            'fore.L': (-30 * k, 0, 0), 'fore.R': (-30 * k, 0, 0), 'ear.L': (0, 0, 20 * k), 'ear.R': (0, 0, -20 * k),
            'root_loc': (0, 0.12 * k, 0)}


def win(f):   # stand up and drum the chest, then hop
    t = EASE(min(f / 12, 1))
    d = S(TAU * f / 8)
    hop = max(0, S(TAU * f / 30)) if f > 30 else 0
    return {'body': (-28 * t, 0, 0), 'head': (-10 * t, 0, 8 * S(TAU * f / 30)), 'jaw': (18 * t, 0, 0),
            'fore.L': (-95 * t + 25 * d, 0, -40 * t), 'fore.R': (-95 * t - 25 * d, 0, 40 * t),
            'leg.L': (18 * t, 0, 0), 'leg.R': (18 * t, 0, 0), 'tail2': (20 * d, 0, 0),
            'root_loc': (0, 0, 0.06 * t + 0.14 * hop)}


CLIPS = {'Walk': (20, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (90, idle)}
PREVIEW = dict(target=(0, -0.1, 0.8), ortho=2.8, shots=[('Attack', 12), ('Win', 20)], loop='Walk', player=9)
