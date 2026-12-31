# Independent re-computation for PersonaGest (arXiv 2605.07252v1) checks.
# (a) Exact null distribution of the Wilcoxon signed-rank statistic for n paired samples,
#     minimum attainable p-value, and minimum n needed for p < 0.0001.
# (b) Runtime shares from Table 6 vs the sentence "CMT ~60% and SRT ~21%".
# (c) Cross-table consistency of PersonaGest rows.

# Standard normal upper tail P(Z > x) = 0.5 * erfc(x / sqrt 2), erfc via Abramowitz-Stegun 7.1.26.
function NormalUpperTail([double]$x) {
  $u = $x / [math]::Sqrt(2.0)
  $t = 1.0 / (1.0 + 0.3275911 * $u)
  $poly = (((((1.061405429*$t - 1.453152027)*$t) + 1.421413741)*$t - 0.284496736)*$t + 0.254829592)*$t
  return 0.5 * $poly * [math]::Exp(-$u*$u)
}

"=== (a) Wilcoxon signed-rank: exact null distribution by enumerating all 2^n sign patterns ==="
foreach ($n in 4, 5, 6, 8, 10, 14, 15) {
  $ranks = 1..$n
  $total = ($ranks | Measure-Object -Sum).Sum           # n(n+1)/2
  $hist = @{}                                            # W+ -> count
  $patterns = [int][math]::Pow(2, $n)
  for ($mask = 0; $mask -lt $patterns; $mask++) {
    $w = 0
    for ($i = 0; $i -lt $n; $i++) { if (($mask -band (1 -shl $i)) -ne 0) { $w += $ranks[$i] } }
    if ($hist.ContainsKey($w)) { $hist[$w]++ } else { $hist[$w] = 1 }
  }
  # two-sided exact p for the most extreme observed W+ (0 or total): P(W+ <= 0 or W+ >= total) = 2/patterns
  $pMinTwoSided = 2.0 / $patterns
  $pMinOneSided = 1.0 / $patterns
  "  n={0,2}: 2^n={1,6} sign patterns | min two-sided exact p = {2:E4} | min one-sided = {3:E4}" -f $n, $patterns, $pMinTwoSided, $pMinOneSided
}
"  -> At n = 5 the smallest two-sided exact p is 2/32 = 0.0625 (one-sided 0.03125). p < 0.0001 is unattainable."
"  -> Two-sided p < 0.0001 first becomes possible at n = 15 (2/32768 = 6.1e-5); one-sided at n = 14."
""
"  Normal approximation at n = 5, all differences same sign (W+ = 0):"
$sigma5 = [math]::Sqrt(5*6*11/24.0); $mu5 = 5*6/4.0
$z = [math]::Abs((0 - $mu5) / $sigma5)
$pApprox = 2 * (NormalUpperTail $z)
"     mu = {0:N2}, sigma = {1:N4}, |z| = {2:N4}, two-sided p ~ {3:N4}  (approximation is unreliable at n=5; still far above 0.0001)" -f $mu5, $sigma5, $z, $pApprox
""
"=== (b) Runtime shares (Table 6, seconds per second of motion, A100) ==="
[double]$audio = 0.00179
$enc = 0.00027 + 0.00023 + 0.00023 + 0.00022
$dec = 0.00029 + 0.00022 + 0.00023 + 0.00022
[double]$cmt = 0.02643; [double]$srt = 0.00932; [double]$tot = 0.038
$sum = $audio + $enc + $dec + $cmt + $srt
"  sum of listed components = {0:N5}  (Table 6 Total = {1})" -f $sum, $tot
"  CMT / Total = {0:P1}   (text: ~60%)" -f ($cmt / $tot)
"  SRT / Total = {0:P1}   (text: ~21%)" -f ($srt / $tot)
"  CMT / sum  = {0:P1};  SRT / sum = {1:P1}" -f ($cmt / $sum), ($srt / $sum)
"  text 60% + 21% = 81%; residual 19% would be {0:N4} s/s, but encoders+audio+decoders total only {1:N4} s/s ({2:P1})" -f ($tot * 0.19), ($audio + $enc + $dec), (($audio + $enc + $dec) / $tot)
""
"=== (c) Cross-table consistency ==="
"  Table 1 Ours zero-shot  FGD 2.311 / FGDsk 2.660 / BC 0.826+-0.040 / Div 11.970"
"  Table 4 Ours zero-shot  FGD 2.311 / FGDsk 2.660 / BC 0.826+-0.040 / Div 11.970   -> identical"
"  Table 12(a) (0.6,0.4)   FGD 2.311 / Div 11.970 / LVD 4.63 ; (b) r=0.2 FGD 2.311   -> identical to Table 1"
"  Table 3 Ours            FGD 0.956 (x1e-3) / FGDsk 0.517 (x1e-1) / NBC 1.389 / Div 6.389"
"  Table 4 RVQ-VAE(Ours) zero-shot  FGD 0.956 / FGDsk 5.169 / NBC 1.389 / Div 6.389  -> FGDsk 5.169 = 0.517 x 10 (scaling), OK"
"  Table 7 Ours seen       FGD 0.179 (x1e-3) ;  Table 4 / Table 11 seen FGD 1.787  -> 10x apart, no scaling note in Table 4 caption"
"  Table 8 Ours seen       FGD 2.475 (x1e-5) ;  Table 4 seen 0.248 -> 2.475/10 = 0.2475 -> 0.248 OK"
"  Table 10 semantic Acc: GT 81.49 vs Ours 77.67 -> gap {0:N2} percentage points (text: 'less than 4%')" -f (81.49 - 77.67)
""
"=== (d) Speaker-ID probe chance level (not stated in paper) ==="
"  BEAT2 has 25 speakers; 20 used for train/val, 5 held out. Uniform-guess chance: 1/20 = {0:P1} or 1/25 = {1:P1} or 1/5 = {2:P1}." -f (1/20), (1/25), (1/5)
"  Table 5 Content->All: Ours 12.1, w/o L_cl 9.7, w/o both 17.6. Style->All: Ours 78.9."
