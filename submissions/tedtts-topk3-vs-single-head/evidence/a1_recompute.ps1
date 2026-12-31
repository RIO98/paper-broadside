# Independent re-computation for TED-TTS paper-vs-code checks.
# This is a from-scratch re-implementation of (a) paper Eq.(3) and the released code path,
# and (b) paper Eq.(1) scoring vs the released _select_best_head_loglik scoring.
# It does NOT execute the authors' code. Pure arithmetic.
# NOTE: PowerShell [int] uses banker's rounding; Python int() truncates. We use [math]::Truncate
#       and force [double] on all bounds so [math]::Min/Max resolve to the Double overload.

function ClipD([double]$x, [double]$lo, [double]$hi) { [math]::Max([double]$lo, [math]::Min([double]$hi, [double]$x)) }
function RoundHalfUp([double]$x) { if ($x -ge 0) { [math]::Floor($x + 0.5) } else { -[math]::Floor(-$x + 0.5) } }

[double]$k_p = 25.0; [double]$eps = 0.01; [double]$dmax = 10.0; [int]$Dtilde = 120

"=== (a) Eq.(3): paper  D' = D + round(clip(k*dr))  vs  code  t = int(D + clip(k*dr)) ==="
"{0,8} {1,10} {2,8} {3,10} {4,10} {5,8} {6,5}" -f 'dr','k*dr','trigger','clip','paper_D','code_t','diff'
foreach ($dr in @(0.2, 0.07, 0.06, 0.03, 0.018, 0.012, 0.005, -0.005, -0.012, -0.018, -0.03, -0.06, -0.07, -0.2, 0.5, -0.5)) {
  [double]$raw = $k_p * $dr
  $trig = [math]::Abs($dr) -gt $eps
  if ($trig) { [double]$c = ClipD $raw (-$dmax) $dmax } else { [double]$c = 0.0 }
  [int]$paper = $Dtilde + (RoundHalfUp $c)          # paper: round the clipped delta, add to integer D
  [int]$code  = [int][math]::Truncate($Dtilde + $c) # code: Python int() of the float sum = truncation
  "{0,8:N3} {1,10:N3} {2,8} {3,10:N3} {4,10} {5,8} {6,5}" -f $dr, $raw, $trig, $c, $paper, $code, ($code - $paper)
}
""
"Normal control: dr = +0.2 -> k*dr = 5.0 exactly -> paper 125, code 125 (agree)."
"Minimal counterexample (positive): dr = +0.07 -> k*dr = 1.75 -> paper 122, code 121 (code 1 token lower)."
"Minimal counterexample (negative): dr = -0.018 -> k*dr = -0.45 -> paper 120 (round -> 0), code 119 (floor -> -1)."
"Dead zone: |dr| <= 0.01 -> no trigger -> both unchanged."
""
"Sweep dr in (0.01, 0.40] step 0.001, count non-integer clips and how many differ:"
foreach ($sign in @(1, -1)) {
  $nonInt = 0; $differ = 0; $lower = 0
  for ($i = 11; $i -le 400; $i++) {
    [double]$dr = $sign * $i / 1000.0
    [double]$c = ClipD ($k_p * $dr) (-$dmax) $dmax
    if ([math]::Abs($c - [math]::Round($c)) -gt 1e-9) {
      $nonInt++
      $p = (RoundHalfUp $c); $q = [int][math]::Floor($c)   # D integer => int(D+c) = D + floor(c)
      if ($p -ne $q) { $differ++; if ($q -lt $p) { $lower++ } }
    }
  }
  "  dr {0}: non-integer = {1}, paper != code = {2}, of which code lower = {3}" -f $(if ($sign -gt 0) {'positive'} else {'negative'}), $nonInt, $differ, $lower
}
""
"=== (b) Eq.(1): paper score = sum(pi_hat * log A)  vs  code score = sum(A_norm * log(pi_hat)) ==="
[double[]]$pi = @(0.4, 0.4, 0.2)
[double[]]$X  = @(0.01, 0.79, 0.20)   # concentrated on position 2
[double[]]$Y  = @(0.35, 0.35, 0.30)   # spread over all three
function Score-Paper([double[]]$pi, [double[]]$A) { $s = 0.0; for ($t = 0; $t -lt $pi.Length; $t++) { $s += $pi[$t] * [math]::Log($A[$t] + 1e-10) }; $s }
function Score-Code([double[]]$pi, [double[]]$A)  { $s = 0.0; for ($t = 0; $t -lt $pi.Length; $t++) { $s += $A[$t] * [math]::Log($pi[$t] + 1e-10) }; $s }
"pi_hat = [$($pi -join ', ')]"
"Head X = [$($X -join ', ')]   Head Y = [$($Y -join ', ')]"
$px = Score-Paper $pi $X; $py = Score-Paper $pi $Y; $cx = Score-Code $pi $X; $cy = Score-Code $pi $Y
"paper Eq.(1): score(X) = {0:N4}   score(Y) = {1:N4}   -> argmax = {2}" -f $px, $py, $(if ($px -gt $py) {'X'} else {'Y'})
"code loglik : score(X) = {0:N4}   score(Y) = {1:N4}   -> argmax = {2}" -f $cx, $cy, $(if ($cx -gt $cy) {'X'} else {'Y'})
"Normal control (X == Y): identical scores, same head."
""
"=== (c) Table 4 average checks ==="
[double[]]$ours = @(3.387,1.704,3.218,3.210,3.211); [double[]]$woLocal = @(3.728,3.203,5.670,8.179,11.594)
[double[]]$woEOS = @(1.941,2.404,5.638,7.650,9.158); [double[]]$base = @(5.778,6.912,7.100,8.232,12.032)
function MeanD([double[]]$a) { ($a | Measure-Object -Sum).Sum / $a.Length }
"mean Ours={0:N4}  w/o local={1:N4}  w/o EOS={2:N4}  baseline={3:N4}" -f (MeanD $ours), (MeanD $woLocal), (MeanD $woEOS), (MeanD $base)
"Ours vs w/o local : {0:N4}  (paper 3.53)" -f ((MeanD $woLocal) - (MeanD $ours))
"Ours vs w/o EOS   : {0:N4}  (paper 2.41)" -f ((MeanD $woEOS) - (MeanD $ours))
"Ours vs baseline  : {0:N4}  (paper 5.07; from rounded cells this cannot reach 5.07)" -f ((MeanD $base) - (MeanD $ours))
"x0.75 column: Ours={0}  w/o global EOS={1}  -> lowest = {2}  (paper text: Ours lowest in ALL settings)" -f $ours[0], $woEOS[0], $(if ($woEOS[0] -lt $ours[0]) {'w/o global EOS'} else {'Ours'})
""
"=== (d) Table 5 counts ==="
"ZH: 4996+4989+4980 = {0} (paper 14,965)" -f (4996+4989+4980)
"EN: 5034+5029+5029 = {0} (paper 15,092)" -f (5034+5029+5029)
"Total = {0} (paper 30,057)" -f (14965+15092)
"Segments per emotion if ~4,100x3 + 800x2 per category, x 6 categories, / 7 emotions = {0:N0}  (3.1 says 12,000; A.3 says 1,200)" -f ((4100*3+800*2)*6/7)
"Mean seconds per sample = 59.14*3600/30057 = {0:N2}" -f (59.14*3600/30057)
