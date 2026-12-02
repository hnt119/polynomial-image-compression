"""Exact enclosures for the published four prescribed lifts; see README.md."""
from collections import Counter
from dataclasses import dataclass
from fractions import Fraction
from itertools import combinations_with_replacement
import json
from math import isqrt

SCALE = 2**64


def ceildiv(n, d):
    return -((-n)//d)


@dataclass(frozen=True)
class Interval:
    """The closed dyadic interval [lo/SCALE, hi/SCALE]."""
    lo: int
    hi: int

    @classmethod
    def rational(cls, n, d=1):
        return cls(n*SCALE//d, ceildiv(n*SCALE, d))

    def __add__(self, other):
        return Interval(self.lo + other.lo, self.hi + other.hi)

    def __neg__(self):
        return Interval(-self.hi, -self.lo)

    def __sub__(self, other):
        return self + (-other)

    def __mul__(self, other):
        products = [x*y for x in (self.lo, self.hi) for y in (other.lo, other.hi)]
        return Interval(min(products)//SCALE, ceildiv(max(products), SCALE))

    def __truediv__(self, other):
        assert other.lo > 0
        return self * Interval(SCALE**2//other.hi, ceildiv(SCALE**2, other.lo))

    def sqrt(self):
        assert self.lo >= 0
        high_sq = self.hi*SCALE
        upper = isqrt(high_sq)
        return Interval(isqrt(self.lo*SCALE), upper + (upper*upper < high_sq))


def lift(positive, parameter):
    c = Interval.rational(parameter.numerator, parameter.denominator)
    m = positive[-1]
    assert c.lo > m.hi
    parents = [-x for x in reversed(positive)] + positive
    return [((c + a)/(c - m)).sqrt() for a in parents]


# Each triple (i,j,sign) denotes X_i² + X_j² + sign*X_i*X_j,
# where the positive input magnitudes X_i are indexed in increasing order.
# Exact identities for every group below are proved in README.md.
IDENTITIES = [
    [],
    [[(0,0,1),(0,1,-1)]],
    [[(0,0,1),(1,1,-1)], [(1,1,1),(3,3,-1)], [(2,2,-1),(0,3,-1)]],
    [[(0,0,1),(3,3,-1)], [(2,2,-1),(0,3,-1)],
     [(5,5,-1),(0,3,1)], [(4,4,-1),(1,6,-1)]],
    [[(3,7,1),(3,12,-1),(7,12,-1),(8,8,-1)]],
]


def check_level(positive, level):
    assert positive[0].lo > 0
    assert all(x.hi < y.lo for x, y in zip(positive, positive[1:]))
    records = []
    for i,j in combinations_with_replacement(range(len(positive)), 2):
        x,y = positive[i],positive[j]
        center, product = x*x + y*y, x*y
        for sign, value in ((-1,center-product),(1,center+product)):
            records.append((value.lo,value.hi,(i,j,sign)))
    groups = []
    for lower,upper,label in sorted(records):
        if not groups or groups[-1][1] < lower:
            groups.append([lower,upper,[label]])
        else:
            groups[-1][1] = max(groups[-1][1],upper)
            groups[-1][2].append(label)
    multiple = [labels for _,_,labels in groups if len(labels)>1]
    canonical = lambda blocks: sorted(sorted(block) for block in blocks)
    assert canonical(multiple) == canonical(IDENTITIES[level])
    lower_bound = len(groups)
    upper_bound = len(records) - sum(len(block)-1 for block in IDENTITIES[level])
    assert lower_bound == upper_bound
    return {
        'level':level, 'input_size':2*len(positive), 'branch_evaluations':len(records),
        'separated_interval_components':lower_bound, 'upper_bound_from_identities':upper_bound,
        'component_sizes':dict(sorted(Counter(len(group[2]) for group in groups).items())),
        'minimum_separation_in_units_of_2^-64':min(right[0]-left[1] for left,right in zip(groups,groups[1:])),
        'equal_label_groups':canonical(multiple),
    }


def main():
    parameters = [Fraction(5,3),Fraction(5,2),Fraction(4),Fraction(3)]
    positive = [Interval.rational(1)]
    results = [check_level(positive,0)]
    for k,c in enumerate(parameters, start=1):
        positive = lift(positive,c)
        results.append(check_level(positive,k))
    assert [r['separated_interval_components'] for r in results] == [2,5,17,68,269]
    print(json.dumps({
        'parameters':[str(c) for c in parameters],
        'total_branch_evaluations':sum(r['branch_evaluations'] for r in results),
        'levels':results,
    }, indent=2))


if __name__ == '__main__':
    main()
