"""Offline reference witness; not native PNV, live memory, or physical dynamics."""
import math
from fractions import Fraction
from itertools import product
import json
import random

KAPPA = math.log(2) / (24 * math.pi)
EPS = 0.25
L = KAPPA * math.pi**2 * (2 / EPS + 1 / EPS**2)


def address(bits):
    bits = tuple(bits)
    if any(type(b) is not int or b not in (0, 1) for b in bits):
        raise ValueError('binary genealogy required')
    n = len(bits)
    k = sum(b << j for j, b in enumerate(bits))
    return (1 << n) - 1 + k, Fraction(2*k+1, 1 << n)


def prefix_distance(a, b):
    a, b = tuple(a), tuple(b)
    address(a); address(b)
    if a == b:
        return Fraction(0)
    m = next((j for j, (u, v) in enumerate(zip(a, b)) if u != v), min(len(a), len(b)))
    return Fraction(1, 1 << m)


def adelic_product(q):
    q = abs(Fraction(q))
    if not q:
        raise ValueError('nonzero rational required')
    # Factor numerator and denominator separately; exact finite product.
    result = q
    for n, sign in ((q.numerator, -1), (q.denominator, 1)):
        p = 2
        while p*p <= n:
            while n % p == 0:
                result *= Fraction(p) ** sign
                n //= p
            p += 1
        if n > 1:
            result *= Fraction(n) ** sign
    return result


def baker(x, y):
    if not (0 <= x < 1 and 0 <= y < 1):
        raise ValueError('half-open square required')
    b = int(2*x)
    return 2*x-b, (y+b)/2, b


def inverse_baker(x, y):
    if not (0 <= x < 1 and 0 <= y < 1):
        raise ValueError('half-open square required')
    b = int(2*y)
    return (x+b)/2, 2*y-b


def action(x, y):
    r = (1+math.cos(2*math.pi*(x-y)))/2
    return -KAPPA*math.log((r+EPS)/(1+EPS))


def gradient(x, y):
    a = 2*math.pi*(x-y)
    r = (1+math.cos(a))/2
    return KAPPA*math.pi*math.sin(a)/(r+EPS)


def kick(x, y, eta):
    if not 0 <= eta < 1/L:
        raise ValueError('require 0 <= eta < 1/L')
    return (x-eta*gradient(x,y)) % 1


def step(x, y, eta, history=()):
    u, v, b = baker(x,y)
    return kick(u,v,eta), v, history+(b,)


def circular_gap(x,y):
    return abs((x-y+.5)%1-.5)


def simulate(seed=42, count=256, horizon=32):
    rows=[]
    for eta in (0., .02, .1, .2):
        rng = random.Random(seed)
        gaps=[]; improvements=[]; final=[]; total=0; max_y_error=0.
        for _ in range(count):
            x=rng.random(); y=rng.random(); other=(y+.25)%1
            u,v,_=baker(x,y); p,q,_=baker(x,other)
            a,b,_=step(x,y,eta); c,d,_=step(x,other,eta)
            gaps.append(circular_gap(a,c)); max_y_error=max(max_y_error,abs(v-b),abs(q-d))
            h=(); x0,y0=x,y
            for _ in range(horizon):
                u,v,_=baker(x0,y0)
                x0,y0,h=step(x0,y0,eta,h)
                improvements.append(action(u,v)-action(x0,y0)); total+=1
            if len(h)!=horizon: raise AssertionError('history length')
            final.append(action(x0,y0))
        rows.append(dict(eta=eta, mean_one_step_gap=sum(gaps)/count, max_one_step_gap=max(gaps), min_kick_improvement=min(improvements), mean_kick_improvement=sum(improvements)/total, mean_final_action=sum(final)/count, steps=total, max_history_update_error=max_y_error))
    return rows


def run():
    checks=0
    for n in range(13):
        for bits in product((0,1), repeat=n):
            a,p=address(bits)
            if n:
                parent,pp=address(bits[:-1]); assert (2*p-pp)%2==0; checks+=1
            assert a==(1<<n)-1+sum(b<<j for j,b in enumerate(bits)); checks+=1
    for a in range(1,129):
        for b in range(1,129):
            assert adelic_product(Fraction(a,b))==1; checks+=1
    for a in range(64):
        for b in range(64):
            x,y=Fraction(a,64),Fraction(b,64)
            u,v,_=baker(x,y); assert inverse_baker(u,v)==(x,y); checks+=1
            u,v,_=baker(y,x); assert (v,u)==inverse_baker(x,y); checks+=1
    rng=random.Random(100)
    for _ in range(4096):
        a,b,c=[tuple(rng.randrange(2) for _ in range(rng.randrange(0,25))) for _ in range(3)]
        assert prefix_distance(a,c)<=max(prefix_distance(a,b),prefix_distance(b,c)); checks+=1
    rows={str(seed):simulate(seed) for seed in (42,43,44)}
    for series in rows.values():
        for row in series:
            assert row['min_kick_improvement']>=-1e-14 and row['max_history_update_error']==0; checks+=1
            assert (row['max_one_step_gap']==0 if row['eta']==0 else row['mean_one_step_gap']>0); checks+=1
    return dict(scope='isolated CPU reference, synthetic inputs; no native or physical claim', checks=checks, epsilon=EPS, kappa=KAPPA, derivative_bound=L, seeds=rows)

if __name__=='__main__':
    print(json.dumps(run(),indent=2,sort_keys=True))
