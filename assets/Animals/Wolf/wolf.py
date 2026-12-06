# Wolf (Beast Evolution tier 4 starter, playable: the player IS the wolf).
# Built with the lihfolk-stud-voxel box rig (copied from the arctic_fox example, then reshaped).
# Signature traits: upright pointed ears, long cream muzzle with small fangs, amber eyes under a slanted brow,
# dark back saddle + shoulder hackles, deep chest ruff, long legs, big bushy tail with a light tip.
# Clips: Idle, Walk (trot), Attack (short pounce: windup, leap, recover), Hit (flinch), Win (howl).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Wolf'
STUDS = 5.0
# blue-grey fur in 4 tones with fixed jobs (W2 tops, W1 main, W3 sides, W4 cream underside/muzzle) + dark saddle D1
PALETTE = dict(W1='9eabbd', W2='c0cad7', W3='8494a7', W4='eef1f4', D1='5f6a7e', IN='d0aab4', NS='22252d',
               MO='7a2a3a', TE='fffdf5', PD='3c424e', EY='1d2030', IR='ffb627', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.62), (0, 0.04, 0.90), 'root'),
         ('head', (0, -0.50, 0.92), (0, -0.50, 1.30), 'body'),
         ('jaw', (0, -0.86, 0.92), (0, -1.02, 0.90), 'head'),
         ('tail1', (0, 0.44, 0.76), (0, 0.78, 0.64), 'body'),
         ('tail2', (0, 0.78, 0.64), (0, 1.06, 0.54), 'tail1'),
         ('tail3', (0, 1.06, 0.54), (0, 1.28, 0.54), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.20 * sx, -0.64, 1.26), (0.22 * sx, -0.64, 1.58), 'head'),
              (f'leg.{s}', (0.18 * sx, -0.30, 0.46), (0.18 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.19 * sx, 0.35, 0.46), (0.19 * sx, 0.35, 0.0), 'body')]
HEAD = dict(scale=1.2, pivot=(0, -0.50, 0.92), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: deep chest, slimmer waist, dark saddle on the back
    span(-0.34, 0.40, -0.22, 0.22, 0.36, 0.42, 'W4', 'body')        # belly
    span(-0.44, 0.46, -0.30, 0.30, 0.42, 0.80, 'W1', 'body')        # core
    sym(-0.38, 0.06, 0.30, 0.34, 0.46, 0.76, 'W3', 'body')           # ribcage side step (front only = deep chest)
    span(-0.38, 0.42, -0.26, 0.26, 0.80, 0.86, 'D1', 'body')        # saddle
    span(-0.22, 0.30, -0.14, 0.14, 0.86, 0.89, 'D1', 'body')        # saddle cap
    span(-0.46, -0.20, -0.24, 0.24, 0.86, 0.93, 'D1', 'body')       # shoulder hackles
    span(-0.40, -0.26, -0.16, 0.16, 0.93, 0.97, 'D1', 'body')
    span(-0.54, -0.44, -0.26, 0.26, 0.42, 0.84, 'W4', 'body')       # chest ruff
    span(-0.60, -0.54, -0.17, 0.17, 0.48, 0.74, 'W4', 'body')
    span(-0.63, -0.60, -0.08, 0.08, 0.52, 0.66, 'W4', 'body')
    # legs: long, paws wider than legs, dark toe grooves
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.38, -0.22), (f'hind.{s}', 0.27, 0.43)):
            span(y0, y1, 0.11 * sx, 0.25 * sx, 0.08, 0.46, 'W1', b)
            span(y0 + 0.02, y1 - 0.02, 0.25 * sx, 0.27 * sx, 0.10, 0.40, 'W3', b)    # outer side tone
            span(y0 - 0.04, y1 + 0.02, 0.10 * sx, 0.26 * sx, 0.0, 0.08, 'W4', b)    # paw
            for dx in (0.14, 0.18, 0.22):
                span(y0 - 0.05, y0 - 0.04, (dx - 0.006) * sx, (dx + 0.006) * sx, 0.0, 0.06, 'PD', b)
        span(0.16, 0.50, 0.30 * sx, 0.35 * sx, 0.46, 0.76, 'W3', f'hind.{s}')   # haunch
    # head (scaled 1.2 around the neck): broad skull, long snout
    span(-0.62, -0.44, -0.20, 0.20, 0.82, 1.00, 'W1', 'head')       # neck
    span(-0.86, -0.46, -0.28, 0.28, 0.92, 1.26, 'W1', 'head')       # skull
    span(-0.80, -0.52, -0.22, 0.22, 1.26, 1.31, 'D1', 'head')       # dark crown
    sym(-0.80, -0.54, 0.28, 0.33, 0.92, 1.12, 'W4', 'head')          # cheek ruff
    sym(-0.74, -0.58, 0.33, 0.36, 0.94, 1.04, 'W4', 'head')          # cheek tuft
    span(-1.10, -0.86, -0.14, 0.14, 0.94, 1.08, 'W4', 'head')       # cream muzzle
    span(-1.08, -0.86, -0.10, 0.10, 1.08, 1.11, 'W1', 'head')       # snout bridge
    span(-1.13, -1.10, -0.06, 0.06, 1.02, 1.09, 'NS', 'head')       # nose
    for sx in (1, -1):
        span(-1.075, -1.05, 0.055 * sx, 0.085 * sx, 0.895, 0.94, 'TE', 'head')   # small fangs
    span(-1.02, -0.86, -0.11, 0.11, 0.88, 0.94, 'W4', 'jaw')        # lower jaw
    span(-1.00, -0.88, -0.07, 0.07, 0.94, 0.945, 'MO', 'jaw')       # mouth (shows when open)
    for sx in (1, -1):   # amber eyes above the muzzle, slanted brow (inner end low)
        span(-0.88, -0.86, 0.12 * sx, 0.25 * sx, 1.12, 1.22, 'EY', 'head')
        span(-0.885, -0.88, 0.14 * sx, 0.22 * sx, 1.13, 1.19, 'IR', 'head')
        span(-0.89, -0.885, 0.185 * sx, 0.215 * sx, 1.175, 1.20, 'WH', 'head')
        span(-0.89, -0.885, 0.145 * sx, 0.16 * sx, 1.14, 1.155, 'WH', 'head')
        span(-0.89, -0.86, 0.10 * sx, 0.27 * sx, 1.22, 1.26, 'D1', 'head')
        span(-0.895, -0.86, 0.10 * sx, 0.16 * sx, 1.20, 1.22, 'D1', 'head')
    # ears: tall stepped triangles, dark tips, pale pink inside
    for sx, s in K.sides():
        b = f'ear.{s}'
        rows = ((0.08, 0.32, 1.26, 1.34), (0.11, 0.31, 1.34, 1.42), (0.14, 0.29, 1.42, 1.50), (0.17, 0.27, 1.50, 1.56), (0.19, 0.25, 1.56, 1.60))
        for i, (x0, x1, z0, z1) in enumerate(rows):
            span(-0.70, -0.58, x0 * sx, x1 * sx, z0, z1, 'D1' if i >= 3 else 'W1', b)
        for x0, x1, z0, z1 in ((0.13, 0.27, 1.28, 1.36), (0.16, 0.26, 1.36, 1.44), (0.19, 0.25, 1.44, 1.50)):
            span(-0.715, -0.70, x0 * sx, x1 * sx, z0, z1, 'IN', b)
    # tail: big and bushy, hanging back and down, dark top, light tip
    K.limb((0, 0.42, 0.77), (0, 0.80, 0.63), 0.20, 0.20, 'W1', 'tail1')
    K.limb((0, 0.44, 0.87), (0, 0.78, 0.75), 0.14, 0.06, 'D1', 'tail1')
    K.limb((0, 0.76, 0.64), (0, 1.08, 0.53), 0.30, 0.28, 'W1', 'tail2', extend=0.02)
    K.limb((0, 0.78, 0.79), (0, 1.06, 0.69), 0.20, 0.06, 'D1', 'tail2')
    K.limb((0, 1.06, 0.54), (0, 1.26, 0.54), 0.24, 0.22, 'W2', 'tail3', extend=0.02)
    K.limb((0, 1.25, 0.54), (0, 1.34, 0.54), 0.16, 0.15, 'W4', 'tail3')


def idle(f):
    ph = TAU * f / 90
    tw = max(0, S(TAU * f / 60) - 0.85) * 6
    return {'body': (1.5 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 8 * S(TAU * f / 180)),
            'ear.L': (0, -12 * tw, 0), 'ear.R': (0, 3 * S(ph * 2), 0),
            'tail1': (0, 0, 6 * S(ph)), 'tail2': (0, 0, 9 * S(ph - 0.6)), 'tail3': (0, 0, 12 * S(ph - 1.2))}


def walk(f):   # trot: diagonal pairs, body bob, head steady, tail swings late
    ph = TAU * f / 18; c = math.cos(ph)
    a = 30 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 2.5 * c, 2 * S(ph)), 'head': (-3 * abs(S(ph)), -3 * c, -2 * S(ph)),
            'ear.L': (5 * abs(c), 0, 0), 'ear.R': (5 * abs(c), 0, 0),
            'tail1': (-6, 0, 8 * S(ph - 0.8)), 'tail2': (0, 0, 10 * S(ph - 1.4)), 'tail3': (0, 0, 12 * S(ph - 2.0)),
            'root_loc': (0, 0, 0.05 * abs(S(ph)))}


def attack(f):   # short pounce: crouch (10 f), leap with paws forward + snap (10 f), land and recover (12 f)
    if f < 10: cr, up = EASE(f / 10), 0
    elif f < 20: u = (f - 10) / 10; cr, up = 1 - EASE(min(u * 2, 1)), S(math.pi * u)
    else: u = (f - 20) / 12; cr, up = S(math.pi * min(u * 1.5, 1)) * 0.6, 0
    snap = max(0, S(math.pi * (f - 13) / 6)) if 13 <= f < 19 else 0
    return {'body': (8 * cr - 12 * up, 0, 0), 'head': (-8 * cr + 12 * up, 0, 0), 'jaw': (28 * snap, 0, 0),
            'leg.L': (-45 * up + 12 * cr, 0, 0), 'leg.R': (-45 * up + 12 * cr, 0, 0),
            'hind.L': (30 * up - 12 * cr, 0, 0), 'hind.R': (30 * up - 12 * cr, 0, 0),
            'ear.L': (-18 * cr, 0, 0), 'ear.R': (-18 * cr, 0, 0),
            'tail1': (-15 * up + 10 * cr, 0, 0), 'tail2': (-12 * up, 0, 0), 'tail3': (-8 * up, 0, 0),
            'root_loc': (0, -0.30 * up, 0.35 * up - 0.08 * cr)}


def hit(f):   # flinch: knocked back, head down, ears flat, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 5 * k), 'head': (14 * k, 0, -8 * k),
            'ear.L': (30 * k, 0, 0), 'ear.R': (30 * k, 0, 0), 'tail1': (20 * k, 0, 0), 'tail2': (10 * k, 0, 0),
            'root_loc': (0, 0.15 * k, 0)}


def win(f):   # howl: sit back, head up, jaw open, tail swish
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 40
    return {'body': (-12 * t, 0, 0), 'head': (-40 * t, 0, 3 * S(ph)), 'jaw': (25 * t * (0.8 + 0.2 * S(ph * 2)), 0, 0),
            'hind.L': (-20 * t, 0, 0), 'hind.R': (-20 * t, 0, 0), 'leg.L': (8 * t, 0, 0), 'leg.R': (8 * t, 0, 0),
            'ear.L': (-10 * t, 0, 0), 'ear.R': (-10 * t, 0, 0),
            'tail1': (10 * t, 0, 14 * S(ph)), 'tail2': (0, 0, 16 * S(ph - 0.8)), 'tail3': (0, 0, 18 * S(ph - 1.6)),
            'root_loc': (0, 0.05 * t, -0.06 * t)}


# Idle last: the rest views are rendered after baking, so the last clip's end pose must be neutral
CLIPS = {'Walk': (18, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (90, idle)}
PREVIEW = dict(target=(0, 0.0, 1.0), ortho=3.8, shots=[('Attack', 15), ('Win', 30)], loop='Walk', player=9)
