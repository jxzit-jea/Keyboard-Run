# Dragon (Beast Evolution official roster, size class Giant, relative size 4.2; premium gamepass animal,
# never required for rebirth). Built with the lihfolk-stud-voxel box rig (original design).
# Signature traits: crimson scaled quadruped with gold belly plates, long neck, horned head with a
# frill, half-raised bat wings (two bones each, orange membranes, scalloped edge), back spikes,
# long tail ending in a spade, amber eyes.
# Clips: Idle, Walk (prowl, wings folded), Attack (wing flare + neck lunge bite), Hit (flinch), Win (rear + spread wings + roar).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Dragon'
STUDS = 5.0
# crimson scales in 4 tones (D2 tops, D1 main, D3 sides, D4 dark) + gold belly G1/G2, membrane M1/M2, horns HN
PALETTE = dict(D1='c8343a', D2='e0504f', D3='a2262f', D4='741a24', G1='f2c45a', G2='d9a23c', M1='ff9a3c',
               M2='e0742a', HN='3a2a2e', HL='5a4a50', TE='fffdf5', MO='5a1420', EY='1d2030', IR='ffd23a', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH', 'TE')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.04, 0.66), (0, 0.04, 0.98), 'root'),
         ('neck', (0, -0.44, 0.88), (0, -0.74, 1.22), 'body'),
         ('head', (0, -0.76, 1.22), (0, -0.76, 1.50), 'neck'),
         ('jaw', (0, -0.98, 1.18), (0, -1.30, 1.14), 'head'),
         ('tail1', (0, 0.52, 0.86), (0, 0.98, 0.70), 'body'),
         ('tail2', (0, 0.98, 0.70), (0, 1.42, 0.60), 'tail1'),
         ('tail3', (0, 1.42, 0.60), (0, 1.80, 0.62), 'tail2')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'wing.{s}', (0.26 * sx, -0.16, 0.98), (0.58 * sx, -0.06, 1.38), 'body'),
              (f'wing2.{s}', (0.58 * sx, -0.06, 1.38), (0.90 * sx, 0.12, 1.20), f'wing.{s}'),
              (f'leg.{s}', (0.22 * sx, -0.30, 0.56), (0.22 * sx, -0.30, 0.0), 'body'),
              (f'hind.{s}', (0.24 * sx, 0.40, 0.58), (0.24 * sx, 0.40, 0.0), 'body')]
HEAD = dict(scale=1.2, pivot=(0, -0.76, 1.22), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # body: strong chest, gold belly plates, back spikes
    span(-0.46, 0.56, -0.28, 0.28, 0.50, 0.94, 'D1', 'body')        # core
    span(-0.40, 0.50, -0.20, 0.20, 0.44, 0.50, 'G1', 'body')        # belly
    for y in (-0.36, -0.20, -0.04, 0.12, 0.28):
        span(y, y + 0.02, -0.205, 0.205, 0.44, 0.50, 'G2', 'body')  # belly plate lines
    sym(-0.42, 0.52, 0.28, 0.32, 0.54, 0.90, 'D3', 'body')           # side step
    span(-0.42, 0.52, -0.22, 0.22, 0.94, 0.99, 'D2', 'body')        # back
    span(-0.54, -0.46, -0.22, 0.22, 0.54, 0.90, 'G1', 'body')       # chest plate
    for y in (-0.34, -0.14, 0.06, 0.26, 0.46):                       # back spikes
        span(y, y + 0.10, -0.05, 0.05, 0.99, 1.07, 'HN', 'body')
        span(y + 0.02, y + 0.08, -0.03, 0.03, 1.07, 1.12, 'HL', 'body')
    # legs: muscular, dark claws
    for sx, s in K.sides():
        for b, y0, y1 in ((f'leg.{s}', -0.40, -0.20), (f'hind.{s}', 0.30, 0.52)):
            span(y0, y1, 0.12 * sx, 0.30 * sx, 0.08, 0.58, 'D1', b)
            span(y0 + 0.02, y1 - 0.02, 0.30 * sx, 0.32 * sx, 0.12, 0.52, 'D3', b)
            span(y0 - 0.06, y1 + 0.02, 0.11 * sx, 0.31 * sx, 0.0, 0.08, 'D4', b)
            for dx in (0.15, 0.21, 0.27):
                span(y0 - 0.11, y0 - 0.06, (dx - 0.02) * sx, (dx + 0.02) * sx, 0.0, 0.05, 'HN', b)
        span(0.22, 0.58, 0.32 * sx, 0.36 * sx, 0.52, 0.84, 'D3', f'hind.{s}')     # thigh
    # neck: three stepped segments with gold throat plates
    K.limb((0, -0.40, 0.82), (0, -0.78, 1.24), 0.26, 0.26, 'D1', 'neck')
    K.limb((0, -0.44, 0.76), (0, -0.78, 1.14), 0.14, 0.14, 'G1', 'neck')   # throat
    for t in (0.2, 0.5, 0.8):
        y = -0.40 - 0.38 * t; z = 0.82 + 0.42 * t + 0.14
        span(y - 0.04, y + 0.04, -0.03, 0.03, z, z + 0.06, 'HN', 'neck')
    # head: long snout, horns sweeping back, frill, fangs
    span(-1.02, -0.70, -0.20, 0.20, 1.12, 1.42, 'D1', 'head')       # skull
    span(-1.30, -1.00, -0.14, 0.14, 1.16, 1.34, 'D1', 'head')       # snout
    span(-1.28, -1.00, -0.10, 0.10, 1.34, 1.37, 'D2', 'head')       # snout ridge
    span(-0.98, -0.72, -0.16, 0.16, 1.42, 1.46, 'D2', 'head')       # crown
    for sx in (1, -1):
        span(-1.305, -1.29, 0.04 * sx, 0.09 * sx, 1.28, 1.32, 'D4', 'head')      # nostril
        span(-1.03, -1.01, 0.08 * sx, 0.19 * sx, 1.28, 1.36, 'EY', 'head')
        span(-1.035, -1.03, 0.10 * sx, 0.17 * sx, 1.29, 1.34, 'IR', 'head')
        span(-1.035, -1.03, 0.13 * sx, 0.14 * sx, 1.29, 1.34, 'EY', 'head')      # slit pupil
        span(-1.04, -1.035, 0.15 * sx, 0.17 * sx, 1.32, 1.34, 'WH', 'head')
        span(-1.04, -1.00, 0.06 * sx, 0.21 * sx, 1.36, 1.40, 'D4', 'head')       # angry brow
        span(-0.94, -0.84, 0.20 * sx, 0.22 * sx, 1.18, 1.36, 'D3', 'head')       # cheek
        # horns: up and back in steps, dark to light tip
        span(-0.84, -0.72, 0.10 * sx, 0.18 * sx, 1.46, 1.56, 'HN', 'head')
        span(-0.76, -0.62, 0.12 * sx, 0.19 * sx, 1.56, 1.64, 'HN', 'head')
        span(-0.66, -0.54, 0.14 * sx, 0.20 * sx, 1.62, 1.70, 'HL', 'head')
        # frill: stepped plates behind the jaw
        span(-0.76, -0.70, 0.20 * sx, 0.30 * sx, 1.14, 1.36, 'M2', 'head')
        span(-0.74, -0.70, 0.30 * sx, 0.36 * sx, 1.20, 1.30, 'M1', 'head')
        for y in (-1.26, -1.16, -1.06):
            span(y, y + 0.04, 0.10 * sx, 0.14 * sx, 1.10, 1.17, 'TE', 'head')    # fangs
    span(-1.26, -0.94, -0.12, 0.12, 1.08, 1.16, 'D1', 'jaw')
    span(-1.24, -0.96, -0.09, 0.09, 1.05, 1.08, 'G1', 'jaw')
    span(-1.22, -0.98, -0.08, 0.08, 1.16, 1.165, 'MO', 'jaw')
    # wings: arm bones, fingers, stepped membrane with a scalloped trailing edge
    for sx, s in K.sides():
        K.limb((0.26 * sx, -0.16, 0.98), (0.60 * sx, -0.06, 1.40), 0.08, 0.08, 'D3', f'wing.{s}')
        K.limb((0.58 * sx, -0.06, 1.38), (0.92 * sx, 0.12, 1.20), 0.07, 0.07, 'D3', f'wing2.{s}')
        span(-0.10, -0.02, 0.56 * sx, 0.64 * sx, 1.38, 1.48, 'HN', f'wing.{s}')     # thumb claw at the wrist
        cols = ((0.30, 0.38, 1.02, 0.96), (0.38, 0.46, 1.12, 0.92), (0.46, 0.54, 1.22, 0.86), (0.54, 0.60, 1.32, 0.80),
                (0.60, 0.68, 1.34, 0.86), (0.68, 0.76, 1.29, 0.92), (0.76, 0.84, 1.25, 0.88), (0.84, 0.90, 1.21, 0.98))
        for i, (x0, x1, zt, zb) in enumerate(cols):
            bone = f'wing.{s}' if x1 <= 0.60 else f'wing2.{s}'
            y = -0.10 + 0.20 * (x0 - 0.30) / 0.6
            span(y - 0.02, y + 0.02, x0 * sx, x1 * sx, zb, zt, 'M1' if i % 2 == 0 else 'M2', bone)
            span(y - 0.025, y + 0.025, x0 * sx, (x0 + 0.01) * sx, zb, zt, 'D3', bone)     # finger rib
    # tail: tapering, spikes on top, spade tip
    K.limb((0, 0.50, 0.86), (0, 1.00, 0.70), 0.24, 0.22, 'D1', 'tail1')
    K.limb((0, 0.98, 0.70), (0, 1.44, 0.60), 0.17, 0.16, 'D1', 'tail2', extend=0.02)
    K.limb((0, 1.42, 0.60), (0, 1.80, 0.62), 0.11, 0.10, 'D1', 'tail3', extend=0.02)
    for y, z, bone in ((0.70, 0.88, 'tail1'), (0.88, 0.82, 'tail1'), (1.10, 0.76, 'tail2'), (1.30, 0.72, 'tail2')):
        span(y, y + 0.08, -0.03, 0.03, z, z + 0.06, 'HN', bone)
    span(1.76, 1.90, -0.12, 0.12, 0.58, 0.66, 'D4', 'tail3')        # spade
    span(1.90, 1.98, -0.06, 0.06, 0.58, 0.66, 'D4', 'tail3')
    span(1.72, 1.76, -0.08, 0.08, 0.59, 0.65, 'D4', 'tail3')


def idle(f):
    ph = TAU * f / 100
    return {'body': (1.5 * S(ph), 0, 0), 'neck': (-3 * S(ph + 0.4), 0, 6 * S(TAU * f / 200)), 'head': (3 * S(ph + 0.8), 0, 4 * S(TAU * f / 200)),
            'jaw': (4 + 4 * S(ph), 0, 0), 'wing.L': (0, -4 * S(ph), 0), 'wing.R': (0, 4 * S(ph), 0),
            'wing2.L': (0, -6 * S(ph - 0.5), 0), 'wing2.R': (0, 6 * S(ph - 0.5), 0),
            'tail1': (0, 0, 8 * S(ph)), 'tail2': (0, 0, 12 * S(ph - 0.6)), 'tail3': (0, 0, 16 * S(ph - 1.2))}


def walk(f):   # prowl: diagonal pairs, wings tucked lower, neck counter-sways
    ph = TAU * f / 24; c = math.cos(ph)
    a = 26 * S(ph)
    return {'leg.L': (-a, 0, 0), 'hind.R': (-a, 0, 0), 'leg.R': (a, 0, 0), 'hind.L': (a, 0, 0),
            'body': (0, 3 * c, 3 * S(ph)), 'neck': (4 * abs(S(ph)), 0, -5 * S(ph)), 'head': (-3 * abs(S(ph)), 0, -2 * S(ph)),
            'wing.L': (0, 10 + 4 * S(2 * ph), 0), 'wing.R': (0, -10 - 4 * S(2 * ph), 0),
            'tail1': (-4, 0, 10 * S(ph - 0.8)), 'tail2': (0, 0, 12 * S(ph - 1.4)), 'tail3': (0, 0, 16 * S(ph - 2.0)),
            'root_loc': (0, 0, 0.04 * abs(S(ph)))}


def attack(f):   # rear the neck back, wings flare (12 f), lunge bite (6 f), recover (14 f)
    if f < 12: w, l = EASE(f / 12), 0
    elif f < 18: u = (f - 12) / 6; w, l = 1 - EASE(u), EASE(u)
    else: u = (f - 18) / 14; w, l = 0, 1 - EASE(u)
    snap = max(0, S(math.pi * (f - 12) / 6)) if 12 <= f < 18 else 0
    return {'body': (-8 * w + 8 * l, 0, 0), 'neck': (-24 * w + 30 * l, 0, 0), 'head': (-10 * w + 10 * l, 0, 0),
            'jaw': (36 * w + 30 * snap, 0, 0),
            'wing.L': (0, -30 * w, 0), 'wing.R': (0, 30 * w, 0), 'wing2.L': (0, -20 * w, 0), 'wing2.R': (0, 20 * w, 0),
            'leg.L': (-14 * l, 0, 0), 'leg.R': (-14 * l, 0, 0), 'tail1': (10 * w - 10 * l, 0, 0),
            'root_loc': (0, 0.06 * w - 0.34 * l, 0.04 * w)}


def hit(f):
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-8 * k, 0, 6 * k), 'neck': (-16 * k, 0, -12 * k), 'jaw': (16 * k, 0, 0),
            'wing.L': (0, 20 * k, 0), 'wing.R': (0, -20 * k, 0), 'tail1': (16 * k, 0, 0), 'root_loc': (0, 0.14 * k, 0)}


def win(f):   # rear up, spread and beat the wings, roar
    t = EASE(min(f / 15, 1))
    ph = TAU * f / 20
    beat = S(ph)
    return {'body': (-26 * t, 0, 0), 'neck': (-20 * t, 0, 4 * S(ph * 0.5)), 'head': (-10 * t, 0, 0),
            'jaw': (40 * t * (0.85 + 0.15 * S(ph * 3)), 0, 0),
            'wing.L': (0, -40 * t - 20 * beat * t, 0), 'wing.R': (0, 40 * t + 20 * beat * t, 0),
            'wing2.L': (0, -30 * t - 16 * S(ph - 0.6) * t, 0), 'wing2.R': (0, 30 * t + 16 * S(ph - 0.6) * t, 0),
            'leg.L': (-50 * t, 0, 0), 'leg.R': (-40 * t, 0, 0), 'hind.L': (26 * t, 0, 0), 'hind.R': (26 * t, 0, 0),
            'tail1': (10 * t, 0, 14 * S(ph * 0.5)), 'tail2': (0, 0, 16 * S(ph * 0.5 - 0.8)),
            'root_loc': (0, 0.10 * t, 0.26 * t + 0.04 * beat * t)}


CLIPS = {'Walk': (24, walk), 'Attack': (32, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, 0.1, 1.0), ortho=4.2, shots=[('Attack', 12), ('Win', 30)], loop='Walk', player=9)
