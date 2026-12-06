# Cheetah (Beast Evolution official roster, size class Medium, relative size 2.1).
# Built with the lihfolk-stud-voxel box rig (Lion rig, reshaped; original design).
# Signature traits: slim deep-chested runner, long thin legs, small round head, black tear lines from the
# eyes to the mouth, gold coat with black spots, long tail ending in black rings and a white tip.
# Clips: Idle, Walk (light lope), Attack (pounce swipe), Hit (flinch), Win (stretch + tail flick).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Cheetah'
STUDS = 5.0
# gold fur in 4 tones (C2 tops, C1 main, C3 sides, C4 cream belly/muzzle) + black spots SP
PALETTE = dict(C1='e3b04f', C2='f0c56a', C3='c99437', C4='f7ead0', SP='2a2220', NS='2a2220',
               MO='7a2a3a', TE='fffdf5', EY='1d2030', IR='e8a314', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.70), (0, 0.04, 0.92), 'root'),
         ('head', (0, -0.52, 0.92), (0, -0.52, 1.20), 'body'),
         ('jaw', (0, -0.82, 0.90), (0, -0.92, 0.88), 'head'),
         ('tail1', (0, 0.48, 0.84), (0, 0.84, 0.66), 'body'),
         ('tail2', (0, 0.84, 0.66), (0, 1.18, 0.56), 'tail1'),
         ('tail3', (0, 1.18, 0.56), (0, 1.40, 0.66), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'ear.{s}', (0.13 * sx, -0.62, 1.16), (0.15 * sx, -0.62, 1.26), 'head'),
              (f'leg.{s}', (0.15 * sx, -0.32, 0.60), (0.15 * sx, -0.32, 0.0), 'body'),
              (f'hind.{s}', (0.15 * sx, 0.36, 0.62), (0.15 * sx, 0.36, 0.0), 'body')]
HEAD = dict(scale=1.2, pivot=(0, -0.52, 0.92), bones=('head', 'jaw', 'ear.L', 'ear.R'))


def build(K):
    span, sym = K.span, K.sym
    # body: deep chest, tucked waist, slim hips
    span(-0.46, -0.10, -0.20, 0.20, 0.58, 0.92, 'C1', 'body')       # chest
    span(-0.10, 0.48, -0.18, 0.18, 0.66, 0.92, 'C1', 'body')        # waist + hips
    span(-0.44, -0.10, -0.15, 0.15, 0.54, 0.58, 'C4', 'body')       # chest underside
    span(-0.10, 0.40, -0.13, 0.13, 0.62, 0.66, 'C4', 'body')        # tucked belly
    sym(-0.40, -0.12, 0.20, 0.23, 0.62, 0.88, 'C3', 'body')          # shoulder step
    sym(0.12, 0.44, 0.18, 0.21, 0.68, 0.88, 'C3', 'body')            # haunch step
    span(-0.40, 0.44, -0.15, 0.15, 0.92, 0.97, 'C2', 'body')        # back
    span(-0.52, -0.44, -0.14, 0.14, 0.64, 0.88, 'C4', 'body')       # chest front
    # spots: on the back and both sides
    for y, x in ((-0.34, 0.06), (-0.18, -0.08), (-0.02, 0.07), (0.14, -0.06), (0.30, 0.05), (-0.26, -0.02), (0.22, 0.10)):
        span(y, y + 0.06, x - 0.03, x + 0.03, 0.97, 0.975, 'SP', 'body')
    for y, z in ((-0.34, 0.80), (-0.20, 0.70), (-0.04, 0.84), (0.10, 0.74), (0.26, 0.84), (0.38, 0.72), (-0.12, 0.78)):
        sym(y, y + 0.06, 0.20 if y < -0.1 else 0.18, (0.235 if y < -0.1 else 0.215), z, z + 0.06, 'SP', 'body')
    # legs: long and thin, small paws
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.39, -0.25), (f'hind.{s}', 0.29, 0.43)):
            span(y0, y1, 0.08 * sx, 0.21 * sx, 0.07, 0.62, 'C1', b)
            span(y0 + 0.02, y1 - 0.02, 0.21 * sx, 0.23 * sx, 0.12, 0.56, 'C3', b)
            span(y0 - 0.04, y1 + 0.01, 0.08 * sx, 0.22 * sx, 0.0, 0.07, 'C4', b)
            span(y0 + 0.03, y0 + 0.07, 0.215 * sx, 0.235 * sx, 0.30, 0.36, 'SP', b)   # leg spot
        span(0.22, 0.48, 0.21 * sx, 0.24 * sx, 0.62, 0.84, 'C3', f'hind.{s}')        # thigh
    # head: small and round, short muzzle, tear lines
    span(-0.80, -0.50, -0.19, 0.19, 0.88, 1.16, 'C1', 'head')       # skull
    span(-0.76, -0.54, -0.15, 0.15, 1.16, 1.20, 'C2', 'head')       # crown
    span(-0.90, -0.78, -0.12, 0.12, 0.88, 1.00, 'C4', 'head')       # muzzle
    span(-0.88, -0.78, -0.06, 0.06, 1.00, 1.06, 'C1', 'head')       # nose bridge
    span(-0.92, -0.90, -0.05, 0.05, 0.96, 1.01, 'NS', 'head')       # nose
    span(-0.60, -0.48, -0.17, 0.17, 0.82, 0.90, 'C4', 'head')       # throat
    for sx in (1, -1):
        span(-0.815, -0.80, 0.06 * sx, 0.17 * sx, 1.04, 1.12, 'EY', 'head')
        span(-0.82, -0.815, 0.08 * sx, 0.14 * sx, 1.05, 1.10, 'IR', 'head')
        span(-0.825, -0.82, 0.11 * sx, 0.14 * sx, 1.09, 1.11, 'WH', 'head')
        span(-0.82, -0.80, 0.03 * sx, 0.06 * sx, 1.12, 1.15, 'C4', 'head')       # pale eye ring
        span(-0.815, -0.80, 0.06 * sx, 0.09 * sx, 0.92, 1.04, 'SP', 'head')      # tear line down the cheek
        span(-0.905, -0.88, 0.06 * sx, 0.09 * sx, 0.88, 0.94, 'SP', 'head')      # tear line end at the mouth
        span(-0.83, -0.80, 0.06 * sx, 0.16 * sx, 1.12, 1.14, 'C3', 'head')       # brow
        span(-0.905, -0.89, 0.05 * sx, 0.07 * sx, 0.84, 0.88, 'TE', 'head')      # fangs
        for yy, zz in ((-0.70, 1.16), (-0.62, 1.12)):
            span(yy, yy + 0.04, 0.08 * sx, 0.11 * sx, zz, zz + 0.045, 'SP', 'head')   # head spots
    span(-0.86, -0.76, -0.09, 0.09, 0.83, 0.88, 'C4', 'jaw')
    span(-0.85, -0.78, -0.06, 0.06, 0.88, 0.885, 'MO', 'jaw')
    for sx, s in K.sides():   # ears: small, round, dark backs
        b = f'ear.{s}'
        span(-0.66, -0.60, 0.09 * sx, 0.19 * sx, 1.16, 1.24, 'C1', b)
        span(-0.605, -0.60, 0.10 * sx, 0.18 * sx, 1.17, 1.23, 'SP', b)
        span(-0.665, -0.66, 0.11 * sx, 0.17 * sx, 1.18, 1.22, 'C4', b)
    # tail: long, spotted, black rings and white tip
    K.limb((0, 0.46, 0.84), (0, 0.86, 0.66), 0.08, 0.08, 'C1', 'tail1')
    K.limb((0, 0.84, 0.66), (0, 1.20, 0.56), 0.075, 0.075, 'C1', 'tail2', extend=0.02)
    K.limb((0, 1.18, 0.56), (0, 1.42, 0.66), 0.07, 0.07, 'C1', 'tail3', extend=0.02)
    for a, c, bone in (((0, 0.98, 0.62), (0, 1.02, 0.61), 'tail2'), ((0, 1.10, 0.58), (0, 1.14, 0.57), 'tail2'),
                       ((0, 1.24, 0.585), (0, 1.28, 0.60), 'tail3'), ((0, 1.33, 0.62), (0, 1.36, 0.635), 'tail3')):
        K.limb(a, c, 0.09, 0.09, 'SP', bone)
    K.limb((0, 1.38, 0.645), (0, 1.44, 0.67), 0.08, 0.08, 'C4', 'tail3')


def idle(f):
    ph = TAU * f / 90
    return {'body': (1.2 * S(ph), 0, 0), 'head': (-2 * S(ph + 0.6), 0, 10 * S(TAU * f / 180)),
            'ear.L': (0, 0, 5 * S(ph * 2)), 'ear.R': (0, 0, -5 * S(ph * 2)),
            'tail1': (0, 0, 8 * S(ph)), 'tail2': (0, 0, 12 * S(ph - 0.6)), 'tail3': (10 * S(ph * 2), 0, 18 * S(ph - 1.2))}


def walk(f):   # light lope: long strides, spine flex, head steady
    ph = TAU * f / 18; c = math.cos(ph)
    a = 32 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (3 * S(2 * ph), 0, 2 * S(ph)), 'head': (-3 * S(2 * ph), 0, -2 * S(ph)),
            'tail1': (-6, 0, 8 * S(ph - 0.8)), 'tail2': (4 * c, 0, 10 * S(ph - 1.4)), 'tail3': (0, 0, 14 * S(ph - 2.0)),
            'root_loc': (0, 0, 0.05 * abs(S(ph)))}


def attack(f):   # crouch (10 f), pounce with both front paws (8 f), land and recover (14 f)
    if f < 10: w, l = EASE(f / 10), 0
    elif f < 18: u = (f - 10) / 8; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 12) / 6)) if 12 <= f < 18 else 0
    return {'body': (10 * w - 14 * l, 0, 0), 'head': (-8 * w + 10 * l, 0, 0), 'jaw': (24 * snap + 6 * w, 0, 0),
            'leg.L': (20 * w - 70 * l, 0, 0), 'leg.R': (20 * w - 60 * l, 0, 0), 'hind.L': (-20 * w + 30 * l, 0, 0),
            'hind.R': (-20 * w + 30 * l, 0, 0), 'tail1': (16 * w - 20 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.40 * l, -0.10 * w + 0.14 * l)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 6 * k), 'head': (14 * k, 0, -10 * k), 'ear.L': (20 * k, 0, 0), 'ear.R': (20 * k, 0, 0),
            'tail1': (20 * k, 0, 0), 'root_loc': (0, 0.14 * k, 0)}


def win(f):   # big stretch (front low, rear up), then sit tall with a tail flick
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 40
    return {'body': (10 * t, 0, 0), 'head': (-24 * t, 0, 6 * S(ph)), 'jaw': (20 * t * (0.7 + 0.3 * S(ph * 2)), 0, 0),
            'leg.L': (-40 * t, 0, 0), 'leg.R': (-40 * t, 0, 0), 'hind.L': (-10 * t, 0, 0), 'hind.R': (-10 * t, 0, 0),
            'tail1': (-20 * t, 0, 14 * S(ph)), 'tail2': (0, 0, 18 * S(ph - 0.8)), 'tail3': (-20 * t, 0, 24 * S(ph - 1.6)),
            'root_loc': (0, 0, -0.08 * t)}


CLIPS = {'Walk': (18, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (90, idle)}
PREVIEW = dict(target=(0, 0.1, 0.8), ortho=3.4, shots=[('Attack', 15), ('Win', 30)], loop='Walk', player=9)
