* Must remain a balanced 294-city panel, 2007-2018.
use "$clean/analysis_final.dta", clear
assert _N == 3528
isid citycode year, sort
assert inrange(year, 2007, 2018)
bysort citycode: assert _N == 12
quietly levelsof citycode
assert r(r) == 294

assert abs(sqrratiodp - ratiodp^2) < 1e-5 if !missing(ratiodp)
assert abs(sqrratioastp2 - ratioastp2^2) < 1e-5 if !missing(ratioastp2)
assert abs(sqrratiodirect - ratiodirect^2) < 1e-5 if !missing(ratiodirect)
assert abs(sqrratioall - ratioall^2) < 1e-5 if !missing(ratioall)
assert abs(sqrratioap2 - ratioap2^2) < 1e-5 if !missing(ratioap2)

* rail1933 uses the fp suffix; X1 and delta2 use fyp (which is a typo)
assert abs(X1fyp11 - X1*fyp11) < 1e-5 if !missing(X1, fyp11)
assert abs(X1fyp12 - X1*fyp12) < 1e-5 if !missing(X1, fyp12)
assert abs(X1fyp13 - X1*fyp13) < 1e-5 if !missing(X1, fyp13)
assert abs(delta2fyp11 - delta2*fyp11) < 1e-5 if !missing(delta2, fyp11)
assert abs(delta2fyp12 - delta2*fyp12) < 1e-5 if !missing(delta2, fyp12)
assert abs(delta2fyp13 - delta2*fyp13) < 1e-5 if !missing(delta2, fyp13)
assert abs(rail1933fp11 - rail1933*fyp11) < 1e-5 if !missing(rail1933, fyp11)
assert abs(rail1933fp12 - rail1933*fyp12) < 1e-5 if !missing(rail1933, fyp12)
assert abs(rail1933fp13 - rail1933*fyp13) < 1e-5 if !missing(rail1933, fyp13)

quietly count if !missing(seseek, ratiodp, sqrratiodp, secretarycode)
display "Core variables complete: " r(N)
