# Bison (Beast Evolution official roster, size class Large, relative size 3.1).
# Built with the lihfolk-stud-voxel box rig (Lion rig, reshaped; original design).
# Signature traits: towering shoulder hump covered in shaggy dark wool, lighter short-haired rear,
# low heavy head with a woolly beard and two short curved horns, slim legs with wool "pants" in front,
# small tail with a tuft.
# Clips: Idle, Walk (heavy trudge), Attack (head-down horn charge + toss), Hit (flinch), Win (stomp + snort).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Bison'
STUDS = 5.0
# dark wool W1-W3, lighter rear hide H1-H2, horns and hooves
PALETTE = dict(W1='6a4530', W2='86593e', W3='4e3222', H1='a8784f', H2='bf8d60', H3='8a6244', HO='e8dcc0',
               HD='bfae8a', HF='2a201a', NS='1f1714', EY='1d2030', IR='4a2a14', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'HO', 'HD')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.60), (0, 0.04, 1.10), 'root'),
         ('head', (0, -0.50, 0.86), (0, -0.50, 1.16), 'body'),
         ('jaw', (0, -0.94, 0.62), (0, -1.00, 0.60), 'head'),
         ('tail', (0, 0.60, 0.88), (0, 0.66, 0.60), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'leg.{s}', (0.20 * sx, -0.30, 0.52), (0.20 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.20 * sx, 0.42, 0.56), (0.20 * sx, 0.42, 0.0), 'body')]
HEAD = dict(scale=1.12, pivot=(0, -0.50, 0.86), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # rear body: lighter short hide, lower than the front
    span(0.02, 0.62, -0.28, 0.28, 0.50, 0.92, 'H1', 'body')
    sym(0.06, 0.58, 0.28, 0.31, 0.54, 0.88, 'H3', 'body')
    span(0.04, 0.60, -0.22, 0.22, 0.92, 0.96, 'H2', 'body')
    # front body: huge woolly hump, deep chest
    span(-0.50, 0.04, -0.36, 0.36, 0.40, 1.12, 'W2', 'body')        # wool mass
    sym(-0.46, 0.00, 0.36, 0.41, 0.46, 1.04, 'W1', 'body')           # wool side step
    span(-0.44, -0.02, -0.30, 0.30, 1.12, 1.26, 'W2', 'body')       # hump
    span(-0.34, -0.08, -0.22, 0.22, 1.26, 1.32, 'W1', 'body')       # hump top
    span(-0.56, -0.48, -0.30, 0.30, 0.42, 1.00, 'W1', 'body')       # chest front
    span(-0.40, 0.00, -0.26, 0.26, 0.34, 0.40, 'W3', 'body')        # chest wool hanging down
    span(0.00, 0.06, -0.38, 0.38, 0.44, 1.10, 'W3', 'body')         # wool edge (dark band where wool meets hide)
    # legs: slim, wool pants on the front legs, dark hooves
    for sx, s in K.sides():
        for b, y0, y1, col in ((f'leg.{s}', -0.38, -0.22, 'W1'), (f'hind.{s}', 0.34, 0.50, 'H1')):
            span(y0, y1, 0.12 * sx, 0.28 * sx, 0.08, 0.56, col, b)
            span(y0 - 0.02, y1 + 0.02, 0.11 * sx, 0.29 * sx, 0.0, 0.08, 'HF', b)
            span(y0 - 0.03, y1 + 0.01, 0.195 * sx, 0.205 * sx, 0.0, 0.07, 'NS', b)   # split hoof
        span(-0.42, -0.18, 0.10 * sx, 0.31 * sx, 0.28, 0.56, 'W2', f'leg.{s}')      # wool pants
        span(0.28, 0.58, 0.29 * sx, 0.33 * sx, 0.50, 0.80, 'H3', f'hind.{s}')       # haunch
    # head: low, broad, woolly crown, beard, short curved horns
    span(-1.00, -0.50, -0.26, 0.26, 0.60, 1.08, 'W1', 'head')       # head + face
    span(-0.90, -0.50, -0.30, 0.30, 0.86, 1.16, 'W2', 'head')       # woolly crown
    span(-0.84, -0.54, -0.22, 0.22, 1.16, 1.22, 'W2', 'head')
    span(-1.08, -0.98, -0.18, 0.18, 0.62, 0.82, 'W3', 'head')       # muzzle
    span(-1.10, -1.08, -0.12, 0.12, 0.70, 0.80, 'NS', 'head')       # nose
    for sx in (1, -1):
        span(-1.105, -1.08, 0.05 * sx, 0.09 * sx, 0.72, 0.77, 'HF', 'head')   # nostrils
        span(-1.01, -0.99, 0.12 * sx, 0.22 * sx, 0.90, 0.98, 'EY', 'head')
        span(-1.015, -1.01, 0.14 * sx, 0.20 * sx, 0.91, 0.96, 'IR', 'head')
        span(-1.02, -1.015, 0.17 * sx, 0.20 * sx, 0.96, 0.975, 'WH', 'head')
        span(-1.02, -0.99, 0.10 * sx, 0.24 * sx, 0.98, 1.02, 'W2', 'head')    # brow wool
        # horns: out sideways, then up, pale tips
        span(-0.80, -0.68, 0.30 * sx, 0.44 * sx, 1.02, 1.12, 'HD', 'head')
        span(-0.80, -0.68, 0.42 * sx, 0.50 * sx, 1.12, 1.24, 'HD', 'head')
        span(-0.79, -0.69, 0.43 * sx, 0.49 * sx, 1.24, 1.32, 'HO', 'head')
    span(-0.98, -0.62, -0.16, 0.16, 0.40, 0.62, 'W1', 'jaw')        # beard
    span(-0.92, -0.70, -0.10, 0.10, 0.32, 0.40, 'W3', 'jaw')
    # tail: thin, dark tuft
    K.limb((0, 0.60, 0.90), (0, 0.68, 0.62), 0.06, 0.06, 'H3', 'tail')
    K.limb((0, 0.68, 0.64), (0, 0.70, 0.52), 0.10, 0.10, 'W3', 'tail')


def idle(f):
    ph = TAU * f / 110
    return {'body': (1.2 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 6 * S(TAU * f / 220)),
            'jaw': (3 * S(ph * 3), 0, 0), 'tail': (0, 0, 14 * S(ph * 2))}


def walk(f):   # trudge: diagonal pairs, hump rolls, head swings
    ph = TAU * f / 26; c = math.cos(ph)
    a = 24 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 3 * S(ph)), 'head': (3 * abs(S(ph)), 0, -5 * S(ph)), 'tail': (0, 0, 12 * S(ph)),
            'root_loc': (0, 0, 0.03 * abs(S(ph)))}


def attack(f):   # head down + paw the ground (12 f), charge with an upward horn toss (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    paw = 20 * S(TAU * f / 6) * w if f < 12 else 0
    return {'body': (6 * w - 8 * l, 0, 0), 'head': (26 * w - 34 * l, 0, 0),
            'leg.R': (-20 * w + paw - 16 * l, 0, 0), 'leg.L': (-16 * l, 0, 0), 'hind.L': (16 * l, 0, 0), 'hind.R': (16 * l, 0, 0),
            'tail': (-20 * l, 0, 0), 'root_loc': (0, 0.04 * w - 0.40 * l, 0.06 * l)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-6 * k, 0, 5 * k), 'head': (-14 * k, 0, -10 * k), 'tail': (20 * k, 0, 0),
            'root_loc': (0, 0.12 * k, 0)}


def win(f):   # stomp front hooves, toss the head, snort
    ph = TAU * f / 20
    t = EASE(min(f / 10, 1))
    return {'leg.L': (-24 * max(0, S(ph)) * t, 0, 0), 'leg.R': (-24 * max(0, -S(ph)) * t, 0, 0),
            'body': (-6 * t, 0, 3 * S(ph)), 'head': (-14 * t + 10 * S(ph * 2), 0, 12 * S(ph)), 'jaw': (10 * abs(S(ph * 2)), 0, 0),
            'tail': (-20 * t, 0, 20 * S(ph * 2)), 'root_loc': (0, 0, 0.04 * t)}


CLIPS = {'Walk': (26, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (110, idle)}
PREVIEW = dict(target=(0, 0.1, 0.8), ortho=3.6, shots=[('Attack', 12), ('Win', 15)], loop='Walk', player=9)
