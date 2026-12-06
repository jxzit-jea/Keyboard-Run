# Turtle (Beast Evolution official roster, size class Small, relative size 1.3).
# Built with the lihfolk-stud-voxel box rig (our Hamster/Lion standard; original design).
# Signature traits: high stepped shell dome with darker plate seams and a cream rim, teal-olive skin,
# beak-like snout on a stretchy neck, four stubby flipper legs with claws, small pointed tail.
# Clips: Idle, Walk (plod), Attack (neck lunge bite), Hit (pull into the shell), Win (rear up + spin wiggle).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Turtle'
STUDS = 5.0
# shell greens in 4 tones (G2 top, G1 main, G3 plate seams, G4 dark lower), rim cream, skin teal-olive in 3 tones
PALETTE = dict(G1='5d9a46', G2='7cb85a', G3='3f7232', G4='35602c', RM='e6d79a', RD='c9b674',
               K1='8fb36a', K2='a8c983', K3='6f9150', BL='e9e2b2', BK='3a3a2a', CL='f1e8d0',
               EY='1d2030', IR='3c2a18', WH='ffffff', MO='7a2a3a')
NOSTUD = ('EY', 'IR', 'WH', 'CL')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0, 0.32), (0, 0, 0.70), 'root'),
         ('head', (0, -0.56, 0.32), (0, -0.56, 0.60), 'body'),
         ('jaw', (0, -0.86, 0.34), (0, -0.96, 0.34), 'head'),
         ('tail', (0, 0.58, 0.24), (0, 0.76, 0.18), 'body')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'leg.{s}', (0.40 * sx, -0.34, 0.22), (0.50 * sx, -0.40, 0.0), 'body'),
              (f'hind.{s}', (0.40 * sx, 0.36, 0.22), (0.48 * sx, 0.40, 0.0), 'body')]
HEAD = dict(scale=1.3, pivot=(0, -0.56, 0.32), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # under-plate (plastron) and rim
    span(-0.50, 0.50, -0.40, 0.40, 0.14, 0.22, 'BL', 'body')        # plastron
    span(-0.62, 0.62, -0.54, 0.54, 0.22, 0.30, 'RM', 'body')        # rim
    sym(-0.56, 0.56, 0.54, 0.57, 0.22, 0.28, 'RD', 'body')
    # shell dome: stepped tiers, plates marked by darker seams
    span(-0.56, 0.56, -0.48, 0.48, 0.30, 0.48, 'G1', 'body')        # tier 1
    span(-0.46, 0.46, -0.40, 0.40, 0.48, 0.62, 'G1', 'body')        # tier 2
    span(-0.32, 0.32, -0.28, 0.28, 0.62, 0.72, 'G2', 'body')        # tier 3
    span(-0.18, 0.18, -0.14, 0.14, 0.72, 0.76, 'G2', 'body')        # cap
    span(-0.46, 0.46, -0.40, 0.40, 0.62, 0.625, 'G3', 'body')       # tier seam ring (reads as plate edge)
    for y in (-0.33, -0.11, 0.11, 0.33):                              # plate seams across the dome
        span(y - 0.015, y + 0.015, -0.49, 0.49, 0.30, 0.49, 'G3', 'body')
    for y in (-0.18, 0.0, 0.18):
        span(y - 0.015, y + 0.015, -0.41, 0.41, 0.48, 0.63, 'G3', 'body')
    sym(-0.56, 0.56, 0.20, 0.23, 0.476, 0.49, 'G3', 'body')          # side seams on top of tier 1
    span(-0.56, 0.56, -0.49, 0.49, 0.30, 0.34, 'G4', 'body')        # dark lower band
    # neck + head: blunt beak, eyes on the sides, pale throat
    span(-0.70, -0.46, -0.12, 0.12, 0.24, 0.42, 'K1', 'head')       # neck
    span(-0.94, -0.66, -0.17, 0.17, 0.28, 0.56, 'K1', 'head')       # head
    span(-0.90, -0.70, -0.13, 0.13, 0.56, 0.60, 'K2', 'head')       # head top
    span(-0.86, -0.74, -0.09, 0.09, 0.60, 0.62, 'K2', 'head')
    sym(-0.90, -0.70, 0.17, 0.19, 0.32, 0.52, 'K3', 'head')          # cheek step
    span(-1.00, -0.94, -0.12, 0.12, 0.38, 0.50, 'K1', 'head')       # beak tip
    span(-1.005, -0.99, -0.08, 0.08, 0.38, 0.40, 'BK', 'head')      # beak line
    for sx in (1, -1):
        span(-0.90, -0.76, 0.17 * sx, 0.20 * sx, 0.42, 0.54, 'EY', 'head')
        span(-0.88, -0.78, 0.20 * sx, 0.205 * sx, 0.44, 0.52, 'IR', 'head')
        span(-0.86, -0.83, 0.205 * sx, 0.21 * sx, 0.49, 0.52, 'WH', 'head')
        span(-0.95, -0.93, 0.08 * sx, 0.16 * sx, 0.44, 0.52, 'EY', 'head')     # front-facing eye corner
        span(-0.955, -0.95, 0.10 * sx, 0.14 * sx, 0.48, 0.51, 'WH', 'head')
        span(-1.002, -0.99, 0.03 * sx, 0.06 * sx, 0.46, 0.48, 'BK', 'head')    # nostrils
    span(-0.98, -0.70, -0.12, 0.12, 0.26, 0.34, 'BL', 'jaw')        # lower beak / throat
    span(-0.96, -0.80, -0.08, 0.08, 0.34, 0.345, 'MO', 'jaw')
    # legs: stubby, splayed, pale claws
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.48, -0.24), (f'hind.{s}', 0.26, 0.48)):
            span(y0, y1, 0.36 * sx, 0.58 * sx, 0.06, 0.26, 'K1', b)
            span(y0 + 0.02, y1 - 0.02, 0.58 * sx, 0.61 * sx, 0.08, 0.22, 'K3', b)
            span(y0 - 0.04, y1 + 0.02, 0.38 * sx, 0.62 * sx, 0.0, 0.06, 'K3', b)
            for dx in (0.44, 0.51, 0.58):
                span(y0 - 0.08, y0 - 0.04, (dx - 0.02) * sx, (dx + 0.02) * sx, 0.0, 0.04, 'CL', b)
    span(0.56, 0.74, -0.07, 0.07, 0.16, 0.26, 'K1', 'tail')          # tail
    span(0.74, 0.82, -0.04, 0.04, 0.16, 0.22, 'K3', 'tail')


def idle(f):
    ph = TAU * f / 100
    return {'body': (1 * S(ph), 0, 0), 'head': (-4 * S(ph + 0.6), 0, 12 * S(TAU * f / 200)), 'jaw': (3 + 3 * S(ph), 0, 0),
            'tail': (0, 0, 10 * S(ph * 2)), 'root_loc': (0, 0, 0.01 * S(ph))}


def walk(f):   # plod: diagonal pairs, shell rocks, head bobs forward
    ph = TAU * f / 28; c = math.cos(ph)
    a = 24 * S(ph)
    return {'leg.L': (-a, 0, 8 * S(ph)), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, -8 * S(ph)), 'hind.L': (a, 0, 0),
            'body': (0, 4 * c, 3 * S(ph)), 'head': (3 * abs(S(ph)), 0, -4 * S(ph)), 'tail': (0, 0, 14 * S(ph)),
            'root_loc': (0, 0, 0.02 * abs(S(ph)))}


def attack(f):   # neck pulls back (10 f), lunge out + snap (8 f), recover (14 f)
    if f < 10: w, l = EASE(f / 10), 0
    elif f < 18: u = (f - 10) / 8; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 12) / 6)) if 12 <= f < 18 else 0
    return {'body': (4 * w - 6 * l, 0, 0), 'head': (-14 * w + 18 * l, 0, 0), 'jaw': (30 * snap + 14 * w, 0, 0),
            'leg.L': (-14 * l, 0, 0), 'leg.R': (-14 * l, 0, 0), 'hind.L': (10 * l, 0, 0), 'hind.R': (10 * l, 0, 0),
            'root_loc': (0, 0.08 * w - 0.26 * l, 0.03 * l)}


def hit(f):   # head ducks toward the shell, body jolts
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-6 * k, 0, 4 * k), 'head': (30 * k, 0, -8 * k), 'leg.L': (0, 0, -20 * k), 'leg.R': (0, 0, 20 * k),
            'root_loc': (0, 0.14 * k, 0)}


def win(f):   # rear up on the hind legs, head up, happy wiggle
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 20
    return {'body': (-24 * t, 0, 10 * S(ph) * t), 'head': (-14 * t, 0, -10 * S(ph) * t), 'jaw': (20 * t, 0, 0),
            'leg.L': (-30 * t, 0, 20 * S(ph * 2) * t), 'leg.R': (-30 * t, 0, -20 * S(ph * 2) * t),
            'hind.L': (24 * t, 0, 0), 'hind.R': (24 * t, 0, 0), 'tail': (0, 0, 20 * S(ph * 2)),
            'root_loc': (0, 0, 0.12 * t)}


CLIPS = {'Walk': (28, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, -0.1, 0.4), ortho=2.6, shots=[('Attack', 15), ('Win', 30)], loop='Walk', player=9)
