"""Exact selected V32 scalar kernels (not a new metric); finite sector adapter.
Source: Memory-Ontology 702fded4d0449b249a49c33e06d004c2c5e4e24a,
engines/rdss_relational_dynamics_v32.py blob 7b13b5ce6d534348918032824782461c3458ae4d.
positive/nonnegative from engines/rdss_memory_mechanics_v32.py.
"""
from math import acosh, isfinite

def positive(x):
    if not isfinite(x) or x <= 0: raise ValueError("expected positive finite")
    return x

def nonnegative(x):
    if not isfinite(x) or x < 0: raise ValueError("expected nonnegative finite")
    return x

def disk_distance(z,w):
    if not abs(z)<1 or not abs(w)<1: raise ValueError("open Poincare disk")
    return acosh(1+2*abs(z-w)**2/((1-abs(z)**2)*(1-abs(w)**2)))

def activity(Wp,Wm):
    Wp,Wm=positive(Wp),positive(Wm)
    eta=Wp+Wm
    return eta,Wp-Wm,(Wp-Wm)/eta

def duration(segments):
    return sum(activity(p,m)[0]*nonnegative(dl) for p,m,dl in segments)

def action(start,end,traffic,weight,beta,clue_potential,scale):
    """Source K-U, explicit candidate V=beta/w + scale*clue; fixed sector."""
    dt=positive(duration([traffic])); ell=disk_distance(start,end)
    base=nonnegative(beta)/positive(weight)
    delta=positive(scale)*clue_potential
    if not isfinite(delta): raise ValueError('nonfinite potential')
    k=ell**2/(2*dt); u=(base+delta)*dt
    return {'length':ell,'duration':dt,'kinetic':k,'base_potential':base,
            'clue_potential':delta,'action':k-u,'base_action':k-base*dt}
