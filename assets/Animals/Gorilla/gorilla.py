# Gorilla (Beast Evolution tier 5 starter, playable: the player IS the gorilla).
# Built with the lihfolk-stud-voxel box rig (structure copied from the arctic_fox example, body plan new: knuckle-walker).
# Signature traits: huge arms longer than the legs, high shoulder hump, silver saddle on the back, dark face with a heavy
# brow ridge and sagittal crest, broad dark chest plates, dark knuckles.
# Clips: Idle, Walk (knuckle walk), Attack (two-fist ground slam: windup, slam, recover), Hit (flinch), Win (chest beat).
import math
S, TAU = math.sin, math.tau
EASE = lambda u: u * u * (3 - 2 * u)

NAME = 'Gorilla'
STUDS = 5.0
# charcoal fur in 4 tones (G2 tops, G1 main, G3 sides, SV silver saddle) + dark skin (SK face/chest, SK2 knuckles/feet)
PALETTE = dict(G1='7c7f8e', G2='979aa8', G3='686b7a', SV='dde0e6', SK='967e78', SK2='634f4e', NS='221d1e',
               MO='7a2f35', PD='2c2526', EY='1d2030', IR='7a4b2a', WH='ffffff')
NOSTUD = ('EY', 'IR', 'WH')
GLOW = set()
BONES = [('root', (0, 0, 0), (0, 0, 0.3), None),
         ('body', (0, 0.22, 0.56), (0, -0.10, 1.10), 'root'),
         ('head', (0, -0.40, 1.16), (0, -0.40, 1.50), 'body'),
         ('jaw', (0, -0.70, 1.06), (0, -0.82, 1.03), 'head')]
for s, sx in (('L', 1), ('R', -1)):
    BONES += [(f'arm.{s}', (0.50 * sx, -0.24, 1.12), (0.51 * sx, -0.30, 0.62), 'body'),
              (f'fore.{s}', (0.51 * sx, -0.30, 0.62), (0.52 * sx, -0.32, 0.12), f'arm.{s}'),
              (f'leg.{s}', (0.24 * sx, 0.26, 0.50), (0.24 * sx, 0.22, 0.0), 'body')]
HEAD = dict(scale=1.3, pivot=(0, -0.40, 1.16), bones=('head', 'jaw'))


def build(K):
    span, sym = K.span, K.sym
    # torso: tall chest at the front, lower rump behind (knuckle-walk slope)
    span(-0.42, 0.12, -0.40, 0.40, 0.55, 1.18, 'G1', 'body')        # chest block
    span(0.12, 0.46, -0.32, 0.32, 0.45, 0.92, 'G1', 'body')         # rump
    sym(-0.38, -0.02, 0.40, 0.46, 0.80, 1.20, 'G3', 'body')          # shoulder sides
    span(-0.36, -0.20, -0.40, 0.40, 1.18, 1.26, 'G2', 'body')       # shoulder hump top (front edge)
    span(-0.20, 0.12, -0.36, 0.36, 1.18, 1.22, 'SV', 'body')        # silver saddle (steps down the back)
    span(-0.02, 0.12, -0.38, 0.38, 1.08, 1.18, 'SV', 'body')
    span(0.12, 0.46, -0.32, 0.32, 0.92, 1.00, 'SV', 'body')
    sym(0.14, 0.44, 0.32, 0.35, 0.80, 0.92, 'SV', 'body')
    span(0.20, 0.40, -0.18, 0.18, 1.00, 1.03, 'SV', 'body')
    sym(0.14, 0.42, 0.32, 0.35, 0.52, 0.86, 'G3', 'body')            # rump sides
    span(-0.30, 0.40, -0.26, 0.26, 0.40, 0.45, 'G3', 'body')        # belly underside
    # chest plates and belly (dark skin)
    for sx in (1, -1):
        span(-0.45, -0.42, 0.02 * sx, 0.26 * sx, 0.82, 1.06, 'SK', 'body')
    span(-0.445, -0.42, -0.18, 0.18, 0.60, 0.80, 'SK2', 'body')
    # arms: thick upper arm, thicker forearm, dark knuckle fist on the ground
    for sx, s in K.sides():
        a, f = f'arm.{s}', f'fore.{s}'
        span(-0.38, -0.10, 0.40 * sx, 0.62 * sx, 0.62, 1.16, 'G1', a)
        span(-0.34, -0.14, 0.62 * sx, 0.65 * sx, 0.70, 1.08, 'G3', a)            # outer side tone
        span(-0.46, -0.16, 0.39 * sx, 0.66 * sx, 0.14, 0.62, 'G1', f)
        span(-0.42, -0.20, 0.66 * sx, 0.69 * sx, 0.22, 0.56, 'G3', f)
        span(-0.40, -0.20, 0.40 * sx, 0.60 * sx, 0.62, 0.66, 'G2', f)            # elbow fur tuft
        span(-0.50, -0.14, 0.40 * sx, 0.65 * sx, 0.0, 0.14, 'SK2', f)            # knuckles
        for dx in (0.465, 0.525, 0.585):                                            # finger grooves
            span(-0.51, -0.50, (dx - 0.007) * sx, (dx + 0.007) * sx, 0.0, 0.12, 'PD', f)
        # legs: short, bent, broad dark feet
        span(0.10, 0.38, 0.14 * sx, 0.34 * sx, 0.10, 0.50, 'G1', f'leg.{s}')
        span(0.14, 0.34, 0.34 * sx, 0.37 * sx, 0.16, 0.44, 'G3', f'leg.{s}')
        span(0.00, 0.40, 0.12 * sx, 0.36 * sx, 0.0, 0.10, 'SK2', f'leg.{s}')
        for dx in (0.17, 0.23, 0.29):
            span(-0.01, 0.0, (dx - 0.007) * sx, (dx + 0.007) * sx, 0.0, 0.08, 'PD', f'leg.{s}')
    # head (scaled 1.3): sits low and forward between the shoulders
    span(-0.52, -0.36, -0.18, 0.18, 1.04, 1.20, 'G1', 'head')       # neck
    span(-0.72, -0.40, -0.25, 0.25, 1.06, 1.40, 'G1', 'head')       # skull
    span(-0.62, -0.42, -0.14, 0.14, 1.40, 1.47, 'G2', 'head')       # sagittal crest
    span(-0.58, -0.46, -0.07, 0.07, 1.47, 1.51, 'G2', 'head')
    span(-0.75, -0.72, -0.20, 0.20, 1.08, 1.30, 'SK', 'head')       # face plate
    span(-0.80, -0.72, -0.23, 0.23, 1.28, 1.35, 'SK2', 'head')      # heavy brow ridge
    span(-0.84, -0.72, -0.16, 0.16, 1.06, 1.18, 'SK', 'head')       # muzzle
    for sx in (1, -1):
        span(-0.845, -0.84, 0.03 * sx, 0.08 * sx, 1.12, 1.16, 'NS', 'head')    # nostrils
        span(-0.77, -0.75, 0.04 * sx, 0.18 * sx, 1.185, 1.285, 'EY', 'head')    # eyes under the brow
        span(-0.775, -0.77, 0.06 * sx, 0.15 * sx, 1.195, 1.255, 'IR', 'head')
        span(-0.78, -0.775, 0.115 * sx, 0.15 * sx, 1.245, 1.275, 'WH', 'head')
        span(-0.78, -0.775, 0.075 * sx, 0.088 * sx, 1.205, 1.218, 'WH', 'head')
        span(-0.56, -0.48, 0.25 * sx, 0.29 * sx, 1.18, 1.28, 'SK', 'head')     # small ears
    span(-0.82, -0.70, -0.14, 0.14, 1.00, 1.06, 'SK', 'jaw')        # jaw
    span(-0.80, -0.72, -0.10, 0.10, 1.06, 1.065, 'MO', 'jaw')       # mouth (shows when open)


def idle(f):
    ph = TAU * f / 100
    look = 14 * S(TAU * f / 200)
    return {'body': (1.5 * S(ph), 0, 1 * S(ph / 2)), 'head': (-2 * S(ph + 0.5), 0, look),
            'arm.L': (2 * S(ph), 0, 0), 'arm.R': (2 * S(ph + 0.3), 0, 0),
            'root_loc': (0, 0, 0.01 * S(ph))}


def walk(f):   # knuckle walk: arm with opposite leg, heavy body roll
    ph = TAU * f / 24
    a = 22 * S(ph); l = 20 * S(ph)
    return {'arm.L': (-a, 0, 0), 'arm.R': (a, 0, 0), 'fore.L': (-6 * max(0, S(ph)), 0, 0), 'fore.R': (-6 * max(0, -S(ph)), 0, 0),
            'leg.L': (l, 0, 0), 'leg.R': (-l, 0, 0),
            'body': (2 * abs(S(ph)), 3 * S(ph), 4 * S(ph)), 'head': (-2 * abs(S(ph)), -3 * S(ph), -4 * S(ph)),
            'root_loc': (0, 0, 0.04 * abs(S(ph)))}


def attack(f):   # ground slam: rear up with both fists overhead (12 f), slam (5 f), shake + recover (17 f)
    if f < 12: w, s = EASE(f / 12), 0
    elif f < 17: u = (f - 12) / 5; w, s = 1 - u * u, u * u
    else: u = (f - 17) / 17; w, s = 0, 1 - EASE(u)
    shake = 2 * S(TAU * f / 4) * s if f >= 17 else 0
    arm = -150 * w + 12 * s
    return {'body': (-22 * w + 14 * s, 0, 0), 'head': (12 * w - 10 * s + shake, 0, 0), 'jaw': (20 * w, 0, 0),
            'arm.L': (arm, 0, -10 * w), 'arm.R': (arm, 0, 10 * w), 'fore.L': (-25 * w, 0, 0), 'fore.R': (-25 * w, 0, 0),
            'leg.L': (12 * w, 0, 0), 'leg.R': (12 * w, 0, 0),
            'root_loc': (0, 0.06 * w - 0.10 * s, 0.10 * w - 0.04 * s)}


def hit(f):   # flinch: rocked back, head turns away, settle
    k = S(math.pi * min(f / 6, 1)) if f < 6 else max(0, 1 - (f - 6) / 14)
    return {'body': (-10 * k, 0, 5 * k), 'head': (-10 * k, 0, -12 * k),
            'arm.L': (10 * k, 0, 0), 'arm.R': (10 * k, 0, 0), 'root_loc': (0, 0.14 * k, 0)}


def win(f):   # chest beat: rise up on the legs, fists drum the chest alternately, roar
    t = EASE(min(f / 12, 1))
    ph = TAU * f / 10
    beatL, beatR = max(0, S(ph)), max(0, -S(ph))
    return {'body': (-38 * t, 0, 0), 'head': (20 * t, 0, 0), 'jaw': (22 * t, 0, 0),
            'arm.L': (-75 * t - 25 * beatL * t, 0, -25 * t), 'arm.R': (-75 * t - 25 * beatR * t, 0, 25 * t),
            'fore.L': (-70 * t, 0, 0), 'fore.R': (-70 * t, 0, 0),
            'leg.L': (30 * t, 0, 0), 'leg.R': (30 * t, 0, 0),
            'root_loc': (0, 0.05 * t, 0.12 * t)}


# Idle last: the rest views are rendered after baking, so the last clip's end pose must be neutral
CLIPS = {'Walk': (24, walk), 'Attack': (34, attack), 'Hit': (20, hit), 'Win': (60, win), 'Idle': (100, idle)}
PREVIEW = dict(target=(0, 0.0, 0.85), ortho=3.6, shots=[('Attack', 11), ('Win', 22)], loop='Walk', player=9)
