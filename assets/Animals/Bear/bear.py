# Bear (Beast Evolution official roster, size class Large, relative size 2.9).
# Built with the lihfolk-stud-voxel box rig (Lion rig, reshaped; original design).
# Signature traits: massive rounded body with a shoulder hump, thick pillar legs with pale claws,
# broad head with small round ears, cream muzzle and dark nose, tiny tail, warm brown in stepped tones.
# Clips: Idle, Walk (heavy amble), Attack (rear up + double paw slam), Hit (flinch), Win (stand and roar).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Bear'
STUDS = 5.0
# brown fur in 4 tones (R2 tops, R1 main, R3 sides, R4 dark paws/ears) + cream muzzle M1
PALETTE = dict(R1='a06a3c', R2='ba834c', R3='83552f', R4='5a3822', M1='e2c59a', M2='c7a476', NS='231a16',
               MO='7a2a3a', TE='fffdf5', CL='f1e8d0', EY='1d2030', IR='5a3418', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE', 'CL')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.06, 0.62), (0, 0.06, 1.04), 'root'),
         ('head', (0, -0.52, 0.92), (0, -0.52, 1.28), 'body'),
         ('jaw', (0, -0.90, 0.86), (0, -1.02, 0.84), 'head'),
         ('tail', (0, 0.62, 0.82), (0, 0.72, 0.80), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.22 * sx, -0.58, 1.28), (0.24 * sx, -0.58, 1.40), 'head'),
              (f'leg.{s}', (0.24 * sx, -0.30, 0.56), (0.24 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.24 * sx, 0.40, 0.56), (0.24 * sx, 0.40, 0.0), 'body')]
HEAD = dict(scale=1.15, pivot=(0, -0.52, 0.92), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: round, deep, shoulder hump higher than the rump
    span(-0.46, 0.62, -0.36, 0.36, 0.44, 0.98, 'R1', 'body')        # core
    span(-0.40, 0.56, -0.28, 0.28, 0.38, 0.44, 'R3', 'body')        # belly
    sym(-0.42, 0.58, 0.36, 0.41, 0.50, 0.92, 'R3', 'body')           # side step
    span(-0.40, 0.58, -0.30, 0.30, 0.98, 1.04, 'R2', 'body')        # back
    span(-0.36, 0.06, -0.26, 0.26, 1.04, 1.14, 'R2', 'body')        # shoulder hump
    span(-0.28, -0.02, -0.18, 0.18, 1.14, 1.18, 'R2', 'body')
    span(0.62, 0.68, -0.28, 0.28, 0.52, 0.92, 'R1', 'body')         # round rump
    span(-0.54, -0.46, -0.28, 0.28, 0.50, 0.92, 'R1', 'body')       # chest
    span(0.68, 0.76, -0.08, 0.08, 0.76, 0.86, 'R3', 'tail')          # stub tail
    # legs: thick pillars, dark paws, pale claws
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.42, -0.18), (f'hind.{s}', 0.28, 0.52)):
            span(y0, y1, 0.12 * sx, 0.36 * sx, 0.10, 0.60, 'R1', b)
            span(y0 + 0.02, y1 - 0.02, 0.36 * sx, 0.38 * sx, 0.14, 0.54, 'R3', b)
            span(y0 - 0.06, y1 + 0.02, 0.11 * sx, 0.37 * sx, 0.0, 0.10, 'R4', b)
            for dx in (0.16, 0.24, 0.32):
                span(y0 - 0.10, y0 - 0.06, (dx - 0.02) * sx, (dx + 0.02) * sx, 0.0, 0.06, 'CL', b)
        span(0.20, 0.60, 0.38 * sx, 0.42 * sx, 0.54, 0.86, 'R3', f'hind.{s}')     # haunch
    # head: broad and round, cream muzzle, small eyes
    span(-0.94, -0.54, -0.28, 0.28, 0.84, 1.26, 'R1', 'head')       # skull
    sym(-0.88, -0.58, 0.28, 0.32, 0.90, 1.20, 'R3', 'head')          # cheek step
    span(-0.88, -0.58, -0.22, 0.22, 1.26, 1.32, 'R2', 'head')       # crown
    span(-1.14, -0.92, -0.16, 0.16, 0.86, 1.04, 'M1', 'head')       # muzzle
    span(-1.12, -0.94, -0.10, 0.10, 1.04, 1.08, 'M2', 'head')       # muzzle top
    span(-1.17, -1.14, -0.08, 0.08, 0.96, 1.04, 'NS', 'head')       # nose
    span(-1.15, -1.14, -0.02, 0.02, 0.88, 0.96, 'NS', 'head')       # philtrum
    for sx in (1, -1):
        span(-0.96, -0.94, 0.10 * sx, 0.20 * sx, 1.08, 1.17, 'EY', 'head')
        span(-0.965, -0.96, 0.12 * sx, 0.18 * sx, 1.09, 1.14, 'IR', 'head')
        span(-0.97, -0.965, 0.15 * sx, 0.18 * sx, 1.145, 1.165, 'WH', 'head')
        span(-0.97, -0.94, 0.08 * sx, 0.22 * sx, 1.17, 1.21, 'R3', 'head')     # brow
        span(-1.155, -1.14, 0.06 * sx, 0.09 * sx, 0.82, 0.87, 'TE', 'head')    # fangs
    span(-1.10, -0.94, -0.13, 0.13, 0.81, 0.87, 'M1', 'jaw')
    span(-1.08, -0.96, -0.09, 0.09, 0.87, 0.875, 'MO', 'jaw')
    for sx, s in K.sides():   # ears: small, round, dark inner
        b = f'ear.{s}'
        span(-0.66, -0.54, 0.15 * sx, 0.31 * sx, 1.26, 1.38, 'R1', b)
        span(-0.665, -0.66, 0.18 * sx, 0.28 * sx, 1.28, 1.36, 'R4', b)


def idle(f):
    ph = TAU * f / 110
    return {'body': (1.5 * S(ph), 0, 0), 'head': (-3 * S(ph + 0.6), 0, 8 * S(TAU * f / 220)),
            'ear.L': (0, 0, 5 * S(ph * 2)), 'ear.R': (0, 0, -5 * S(ph * 2)), 'tail': (0, 0, 10 * S(ph * 2))}


def walk(f):   # amble: same-side pairs (pace), heavy roll, head swings low
    ph = TAU * f / 26; c = math.cos(ph)
    a = 24 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.L': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.R': (a, 0, 0),
            'body': (0, 5 * c, 3 * S(ph)), 'head': (4, -4 * c, -5 * S(ph)), 'tail': (0, 0, 10 * S(ph)),
            'root_loc': (0, 0, 0.04 * abs(S(ph)))}


def attack(f):   # rear up (12 f), slam both paws down (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    return {'body': (-40 * w + 8 * l, 0, 0), 'head': (24 * w - 8 * l, 0, 0), 'jaw': (24 * w + 10 * l, 0, 0),
            'leg.L': (-50 * w + 20 * l, 0, -10 * w), 'leg.R': (-50 * w + 20 * l, 0, 10 * w),
            'hind.L': (40 * w, 0, 0), 'hind.R': (40 * w, 0, 0),
            'root_loc': (0, 0.10 * w - 0.24 * l, 0.36 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 6 * k), 'head': (12 * k, 0, -10 * k), 'ear.L': (20 * k, 0, 0), 'ear.R': (20 * k, 0, 0),
            'root_loc': (0, 0.14 * k, 0)}


def win(f):   # stand on the hind legs, arms out, roar
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 40
    return {'body': (-58 * t, 0, 4 * S(ph) * t), 'head': (30 * t, 0, 6 * S(ph)), 'jaw': (34 * t * (0.8 + 0.2 * S(ph * 3)), 0, 0),
            'leg.L': (-30 * t, 0, -30 * t), 'leg.R': (-30 * t, 0, 30 * t),
            'hind.L': (58 * t, 0, 0), 'hind.R': (58 * t, 0, 0), 'root_loc': (0, 0.16 * t, 0.46 * t)}


CLIPS = {'Walk': (26, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (110, idle)}
PREVIEW = dict(target=(0, 0.1, 0.9), ortho=3.6, shots=[('Attack', 12), ('Win', 30)], loop='Walk', player=9)
