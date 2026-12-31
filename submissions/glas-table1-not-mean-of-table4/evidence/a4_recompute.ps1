# Independent re-computation for GLAS (ACM TOMM 2024, 10.1145/3672400), from table values transcribed
# from dl.acm.org/doi/full/10.1145/3672400 (WebFetch extraction, 2026-12-31).
function Avg([double[]]$a) { ($a | Measure-Object -Sum).Sum / $a.Length }
$ds = 'CUHK','AR','XM2VTS','CUFSF','WildSketch'

"=== Table 1 (GLAS row) vs mean of Table 4 (N1,N2,N3) — paper says Table 1 = average over three conditions ==="
#                     CUHK    AR      XM2VTS  CUFSF   WildSketch
$t1 = @{
  FSIM   = @(0.9613, 0.9738, 0.9864, 0.9632, 0.9494)
  alex   = @(0.1108, 0.1098, 0.1151, 0.1022, 0.2036)
  squeeze= @(0.1185, 0.1175, 0.1450, 0.1102, 0.3337)
  vgg    = @(0.2332, 0.2219, 0.2590, 0.2771, 0.3723)
}
$t4 = @{
  FSIM   = @( @(0.9629,0.9616,0.9593), @(0.9759,0.9741,0.9713), @(0.9868,0.9865,0.9858), @(0.9653,0.9635,0.9610), @(0.9421,0.9380,0.9378) )
  alex   = @( @(0.1031,0.1143,0.1149), @(0.0910,0.1107,0.1278), @(0.1380,0.1484,0.1489), @(0.0912,0.1123,0.1032), @(0.2011,0.2111,0.2287) )
  squeeze= @( @(0.1092,0.1186,0.1276), @(0.1032,0.1239,0.1254), @(0.1351,0.1411,0.1602), @(0.1036,0.1115,0.1155), @(0.3352,0.3562,0.3398) )
  vgg    = @( @(0.2152,0.2338,0.2504), @(0.2155,0.2218,0.2284), @(0.2447,0.2602,0.2719), @(0.2599,0.2820,0.2895), @(0.3549,0.3560,0.4059) )
}
$mismatch = 0
foreach ($m in 'FSIM','alex','squeeze','vgg') {
  for ($i = 0; $i -lt 5; $i++) {
    $mean4 = Avg $t4[$m][$i]
    $d = $t1[$m][$i] - $mean4
    $flag = if ([math]::Abs($d) -gt 0.0006) { '  <-- MISMATCH' } else { '' }
    if ($flag) { $mismatch++ }
    "  {0,-10} {1,-11} Table1={2:N4}  mean(T4)={3:N4}  diff={4:+0.0000;-0.0000}{5}" -f $m, $ds[$i], $t1[$m][$i], $mean4, $d, $flag
  }
}
"  cells checked: 20, mismatching beyond +-0.0006: $mismatch"
""
"=== Table 1 competitors (for 'vs second-best method' checks) ==="
$comp = @{
  'CMOS-GAN' = @{ FSIM=@(0.8951,0.8969,0.9600,0.9179,0.9250); alex=@(0.5580,0.5431,0.3367,0.4547,0.4886); squeeze=@(0.5924,0.5849,0.3340,0.4042,0.5578); vgg=@(0.7324,0.6959,0.4903,0.5563,0.5506) }
  'Uvcgan'   = @{ FSIM=@(0.9284,0.9423,0.9756,0.9260,0.9088); alex=@(0.1694,0.1883,0.2450,0.2599,0.3251); squeeze=@(0.2437,0.2210,0.2811,0.2318,0.4670); vgg=@(0.4262,0.3659,0.4203,0.5082,0.5405) }
  'SDGAN-GL' = @{ FSIM=@(0.9428,0.9415,0.9710,0.9495,0.9228); alex=@(0.3392,0.3860,0.2907,0.4323,0.5694); squeeze=@(0.2740,0.3054,0.2060,0.3435,0.4933); vgg=@(0.5160,0.5234,0.4551,0.5701,0.7003) }
  'CFS-FGP'  = @{ FSIM=@(0.9493,0.9618,0.9674,0.9473,0.9374); alex=@(0.3122,0.2189,0.2798,0.3453,0.5072); squeeze=@(0.2547,0.2547,0.2280,0.3167,0.3547); vgg=@(0.4163,0.3249,0.4045,0.4552,0.5700) }
  'DCNP'     = @{ FSIM=@(0.9498,0.9407,0.9743,0.9452,0.9294); alex=@(0.1913,0.1987,0.4044,0.2421,0.2533); squeeze=@(0.2938,0.2703,0.2529,0.3211,0.3942); vgg=@(0.3656,0.3651,0.6336,0.4010,0.4184) }
  'ManiFest' = @{ FSIM=@(0.9526,0.9579,0.9629,0.9586,0.9393); alex=@(0.1667,0.1626,0.2232,0.1447,0.2494); squeeze=@(0.1824,0.1890,0.2681,0.2681,0.3586); vgg=@(0.3284,0.3041,0.3831,0.3047,0.4029) }
}
"  method averages over 5 datasets (FSIM / alex / squeeze / vgg):"
foreach ($k in $comp.Keys) { "    {0,-9} {1:N4} {2:N4} {3:N4} {4:N4}" -f $k, (Avg $comp[$k].FSIM), (Avg $comp[$k].alex), (Avg $comp[$k].squeeze), (Avg $comp[$k].vgg) }
"    GLAS      {0:N4} {1:N4} {2:N4} {3:N4}" -f (Avg $t1.FSIM), (Avg $t1.alex), (Avg $t1.squeeze), (Avg $t1.vgg)
"  Abstract claims (as printed): FSIM +0.0126, alex -0.0610, squeeze -0.0883, vgg -0.0719"
"  vs fixed ManiFest (2nd-best by average):   FSIM {0:+0.0000}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f ((Avg $t1.FSIM) - (Avg $comp['ManiFest'].FSIM)), ((Avg $comp['ManiFest'].alex) - (Avg $t1.alex)), ((Avg $comp['ManiFest'].squeeze) - (Avg $t1.squeeze)), ((Avg $comp['ManiFest'].vgg) - (Avg $t1.vgg))
$perBestF = for ($i = 0; $i -lt 5; $i++) { $t1.FSIM[$i] - [math]::Max($comp['CMOS-GAN'].FSIM[$i], [math]::Max($comp['Uvcgan'].FSIM[$i], [math]::Max($comp['SDGAN-GL'].FSIM[$i], [math]::Max($comp['CFS-FGP'].FSIM[$i], [math]::Max($comp['DCNP'].FSIM[$i], $comp['ManiFest'].FSIM[$i]))))) }
"  vs per-dataset best competitor (FSIM):   gains = {0}  avg = {1:N4}  min = {2:N4}" -f (($perBestF | ForEach-Object { '{0:N4}' -f $_ }) -join ', '), (Avg $perBestF), ($perBestF | Measure-Object -Minimum).Minimum
""
"  Hypothetical: replace the 4 mismatching Table-1 cells by mean(Table 4), recompute headline numbers"
$t1c = @{ FSIM = $t1.FSIM.Clone(); alex = $t1.alex.Clone(); squeeze = $t1.squeeze.Clone(); vgg = $t1.vgg.Clone() }
$t1c.FSIM[4] = Avg $t4.FSIM[4]; $t1c.alex[2] = Avg $t4.alex[2]; $t1c.alex[4] = Avg $t4.alex[4]; $t1c.squeeze[4] = Avg $t4.squeeze[4]
"    corrected GLAS avg: FSIM {0:N4}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f (Avg $t1c.FSIM), (Avg $t1c.alex), (Avg $t1c.squeeze), (Avg $t1c.vgg)
"    vs ManiFest:        FSIM {0:+0.0000}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f ((Avg $t1c.FSIM) - (Avg $comp['ManiFest'].FSIM)), ((Avg $comp['ManiFest'].alex) - (Avg $t1c.alex)), ((Avg $comp['ManiFest'].squeeze) - (Avg $t1c.squeeze)), ((Avg $comp['ManiFest'].vgg) - (Avg $t1c.vgg))
"    WildSketch FSIM corrected = {0:N4}; ManiFest WildSketch FSIM = {1}" -f $t1c.FSIM[4], $comp['ManiFest'].FSIM[4]
""
"=== Table 2 ablation averages claimed in Sec 4.3 ==="
$S = @{
  S1 = @{ FSIM=@(0.9361,0.9533,0.9323,0.9520,0.9260); alex=@(0.1895,0.1492,0.2695,0.1300,0.2756); squeeze=@(0.2043,0.1734,0.3658,0.1347,0.4264); vgg=@(0.3680,0.3447,0.4500,0.3148,0.4162) }
  S4 = @{ FSIM=@(0.9562,0.9721,0.9801,0.9613,0.9421); alex=@(0.1182,0.1131,0.1352,0.1055,0.2098); squeeze=@(0.1247,0.1321,0.1633,0.1181,0.3390); vgg=@(0.2504,0.2274,0.2813,0.2816,0.3759) }
  S6 = @{ FSIM=@(0.9613,0.9738,0.9864,0.9632,0.9494); alex=@(0.1108,0.1098,0.1151,0.1022,0.2036); squeeze=@(0.1185,0.1175,0.1450,0.1102,0.3337); vgg=@(0.2332,0.2219,0.2590,0.2771,0.3723) }
}
"  S4 vs S1: FSIM {0:+0.0000} (paper 0.0224) | alex {1:N4} (0.0664) | squeeze {2:N4} (0.0855) | vgg {3:N4} (paper 0.0854)" -f ((Avg $S.S4.FSIM)-(Avg $S.S1.FSIM)), ((Avg $S.S1.alex)-(Avg $S.S4.alex)), ((Avg $S.S1.squeeze)-(Avg $S.S4.squeeze)), ((Avg $S.S1.vgg)-(Avg $S.S4.vgg))
"  S6 vs S4: FSIM {0:+0.0000} (paper 0.0045) | alex {1:N4} (0.0081) | squeeze {2:N4} (0.0105) | vgg {3:N4} (paper 0.0206)" -f ((Avg $S.S6.FSIM)-(Avg $S.S4.FSIM)), ((Avg $S.S4.alex)-(Avg $S.S6.alex)), ((Avg $S.S4.squeeze)-(Avg $S.S6.squeeze)), ((Avg $S.S4.vgg)-(Avg $S.S6.vgg))
"  S6 row == Table 1 GLAS row: " + ((($S.S6.FSIM -join ',') -eq ($t1.FSIM -join ',')) -and (($S.S6.alex -join ',') -eq ($t1.alex -join ',')) -and (($S.S6.squeeze -join ',') -eq ($t1.squeeze -join ',')) -and (($S.S6.vgg -join ',') -eq ($t1.vgg -join ',')))
""
"=== Table 3 loss ablation averages claimed in Sec 4.4 ==="
$S4p = @{ FSIM=@(0.9499,0.9633,0.9726,0.9579,0.9330); alex=@(0.1203,0.1193,0.1477,0.1083,0.2193); squeeze=@(0.1310,0.1367,0.1720,0.1260,0.3421); vgg=@(0.2784,0.2381,0.2933,0.3021,0.3854) }
$S6p = @{ FSIM=@(0.9582,0.9724,0.9842,0.9610,0.9426); alex=@(0.1159,0.1121,0.1237,0.1197,0.2105); squeeze=@(0.1216,0.1178,0.1481,0.1108,0.3394); vgg=@(0.2428,0.2230,0.2601,0.2796,0.3762) }
"  S4' vs S4: FSIM drop {0:N4} (paper 0.0072) | alex {1:N4} (0.0066) | squeeze {2:N4} (0.0061) | vgg {3:N4} (0.0161)" -f ((Avg $S.S4.FSIM)-(Avg $S4p.FSIM)), ((Avg $S4p.alex)-(Avg $S.S4.alex)), ((Avg $S4p.squeeze)-(Avg $S.S4.squeeze)), ((Avg $S4p.vgg)-(Avg $S.S4.vgg))
"  S6' vs S6: FSIM drop {0:N4} (paper 0.0025) | alex {1:N4} (0.0081) | squeeze {2:N4} (0.0026) | vgg {3:N4} (paper 0.0056)" -f ((Avg $S.S6.FSIM)-(Avg $S6p.FSIM)), ((Avg $S6p.alex)-(Avg $S.S6.alex)), ((Avg $S6p.squeeze)-(Avg $S.S6.squeeze)), ((Avg $S6p.vgg)-(Avg $S.S6.vgg))
""
"=== Table 4 N1 -> N3 (Sec 4.5: FSIM avg decrease 0.0036; LPIPS avg increase 0.0198, 0.0164, 0.0312) ==="
foreach ($m in 'FSIM','alex','squeeze','vgg') {
  $n1 = $t4[$m] | ForEach-Object { $_[0] }; $n3 = $t4[$m] | ForEach-Object { $_[2] }
  if ($m -eq 'FSIM') { "  {0,-8} N1-N3 avg = {1:N4}" -f $m, ((Avg $n1) - (Avg $n3)) } else { "  {0,-8} N3-N1 avg = {1:N4}" -f $m, ((Avg $n3) - (Avg $n1)) }
}
""
"=== Table 5 complexity ==="
"  GLAS(S6) 163.9M vs ManiFest 163M; testing time 0.15s vs CFS-FGP 0.08s (text claims, not recomputed)"
﻿# Independent re-computation for GLAS (ACM TOMM 2024, 10.1145/3672400), from table values transcribed
# from dl.acm.org/doi/full/10.1145/3672400 (WebFetch extraction, 2026-12-31).
function Avg([double[]]$a) { ($a | Measure-Object -Sum).Sum / $a.Length }
$ds = 'CUHK','AR','XM2VTS','CUFSF','WildSketch'

"=== Table 1 (GLAS row) vs mean of Table 4 (N1,N2,N3) — paper says Table 1 = average over three conditions ==="
#                     CUHK    AR      XM2VTS  CUFSF   WildSketch
$t1 = @{
  FSIM   = @(0.9613, 0.9738, 0.9864, 0.9632, 0.9494)
  alex   = @(0.1108, 0.1098, 0.1151, 0.1022, 0.2036)
  squeeze= @(0.1185, 0.1175, 0.1450, 0.1102, 0.3337)
  vgg    = @(0.2332, 0.2219, 0.2590, 0.2771, 0.3723)
}
$t4 = @{
  FSIM   = @( @(0.9629,0.9616,0.9593), @(0.9759,0.9741,0.9713), @(0.9868,0.9865,0.9858), @(0.9653,0.9635,0.9610), @(0.9421,0.9380,0.9378) )
  alex   = @( @(0.1031,0.1143,0.1149), @(0.0910,0.1107,0.1278), @(0.1380,0.1484,0.1489), @(0.0912,0.1123,0.1032), @(0.2011,0.2111,0.2287) )
  squeeze= @( @(0.1092,0.1186,0.1276), @(0.1032,0.1239,0.1254), @(0.1351,0.1411,0.1602), @(0.1036,0.1115,0.1155), @(0.3352,0.3562,0.3398) )
  vgg    = @( @(0.2152,0.2338,0.2504), @(0.2155,0.2218,0.2284), @(0.2447,0.2602,0.2719), @(0.2599,0.2820,0.2895), @(0.3549,0.3560,0.4059) )
}
$mismatch = 0
foreach ($m in 'FSIM','alex','squeeze','vgg') {
  for ($i = 0; $i -lt 5; $i++) {
    $mean4 = Avg $t4[$m][$i]
    $d = $t1[$m][$i] - $mean4
    $flag = if ([math]::Abs($d) -gt 0.0006) { '  <-- MISMATCH' } else { '' }
    if ($flag) { $mismatch++ }
    "  {0,-10} {1,-11} Table1={2:N4}  mean(T4)={3:N4}  diff={4:+0.0000;-0.0000}{5}" -f $m, $ds[$i], $t1[$m][$i], $mean4, $d, $flag
  }
}
"  cells checked: 20, mismatching beyond +-0.0006: $mismatch"
""
"=== Table 1 competitors (for 'vs second-best method' checks) ==="
$comp = @{
  'CMOS-GAN' = @{ FSIM=@(0.8951,0.8969,0.9600,0.9179,0.9250); alex=@(0.5580,0.5431,0.3367,0.4547,0.4886); squeeze=@(0.5924,0.5849,0.3340,0.4042,0.5578); vgg=@(0.7324,0.6959,0.4903,0.5563,0.5506) }
  'Uvcgan'   = @{ FSIM=@(0.9284,0.9423,0.9756,0.9260,0.9088); alex=@(0.1694,0.1883,0.2450,0.2599,0.3251); squeeze=@(0.2437,0.2210,0.2060,0.2318,0.4670); vgg=@(0.4262,0.3659,0.4551,0.5082,0.5405) }
  'SDGAN-GL' = @{ FSIM=@(0.9428,0.9415,0.9710,0.9495,0.9228); alex=@(0.3392,0.3860,0.2907,0.4323,0.5694); squeeze=@(0.2740,0.3054,0.2060,0.3435,0.4933); vgg=@(0.5160,0.5234,0.4551,0.5701,0.7003) }
  'CFS-FGP'  = @{ FSIM=@(0.9493,0.9618,0.9674,0.9473,0.9374); alex=@(0.3122,0.2189,0.2798,0.3453,0.5072); squeeze=@(0.2547,0.2547,0.2280,0.3167,0.3547); vgg=@(0.4163,0.3249,0.4045,0.4552,0.5700) }
  'DCNP'     = @{ FSIM=@(0.9498,0.9407,0.9743,0.9452,0.9294); alex=@(0.1913,0.1987,0.4044,0.2421,0.2533); squeeze=@(0.2938,0.2703,0.2529,0.3211,0.3942); vgg=@(0.3656,0.3651,0.6336,0.4010,0.4184) }
  'ManiFest' = @{ FSIM=@(0.9526,0.9579,0.9629,0.9586,0.9393); alex=@(0.1667,0.1626,0.2232,0.1447,0.2494); squeeze=@(0.1824,0.1890,0.2681,0.2681,0.3586); vgg=@(0.3284,0.3041,0.3831,0.3047,0.4029) }
}
"  method averages over 5 datasets (FSIM / alex / squeeze / vgg):"
foreach ($k in $comp.Keys) { "    {0,-9} {1:N4} {2:N4} {3:N4} {4:N4}" -f $k, (Avg $comp[$k].FSIM), (Avg $comp[$k].alex), (Avg $comp[$k].squeeze), (Avg $comp[$k].vgg) }
"    GLAS      {0:N4} {1:N4} {2:N4} {3:N4}" -f (Avg $t1.FSIM), (Avg $t1.alex), (Avg $t1.squeeze), (Avg $t1.vgg)
"  Abstract claims (as printed): FSIM +0.0126, alex -0.0610, squeeze -0.0883, vgg -0.0719"
"  vs fixed ManiFest (2nd-best by average):   FSIM {0:+0.0000}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f ((Avg $t1.FSIM) - (Avg $comp['ManiFest'].FSIM)), ((Avg $comp['ManiFest'].alex) - (Avg $t1.alex)), ((Avg $comp['ManiFest'].squeeze) - (Avg $t1.squeeze)), ((Avg $comp['ManiFest'].vgg) - (Avg $t1.vgg))
$perBestF = for ($i = 0; $i -lt 5; $i++) { $t1.FSIM[$i] - [math]::Max($comp['CMOS-GAN'].FSIM[$i], [math]::Max($comp['Uvcgan'].FSIM[$i], [math]::Max($comp['SDGAN-GL'].FSIM[$i], [math]::Max($comp['CFS-FGP'].FSIM[$i], [math]::Max($comp['DCNP'].FSIM[$i], $comp['ManiFest'].FSIM[$i]))))) }
"  vs per-dataset best competitor (FSIM):   gains = {0}  avg = {1:N4}  min = {2:N4}" -f (($perBestF | ForEach-Object { '{0:N4}' -f $_ }) -join ', '), (Avg $perBestF), ($perBestF | Measure-Object -Minimum).Minimum
""
"  Hypothetical: replace the 4 mismatching Table-1 cells by mean(Table 4), recompute headline numbers"
$t1c = @{ FSIM = $t1.FSIM.Clone(); alex = $t1.alex.Clone(); squeeze = $t1.squeeze.Clone(); vgg = $t1.vgg.Clone() }
$t1c.FSIM[4] = Avg $t4.FSIM[4]; $t1c.alex[2] = Avg $t4.alex[2]; $t1c.alex[4] = Avg $t4.alex[4]; $t1c.squeeze[4] = Avg $t4.squeeze[4]
"    corrected GLAS avg: FSIM {0:N4}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f (Avg $t1c.FSIM), (Avg $t1c.alex), (Avg $t1c.squeeze), (Avg $t1c.vgg)
"    vs ManiFest:        FSIM {0:+0.0000}  alex {1:N4}  squeeze {2:N4}  vgg {3:N4}" -f ((Avg $t1c.FSIM) - (Avg $comp['ManiFest'].FSIM)), ((Avg $comp['ManiFest'].alex) - (Avg $t1c.alex)), ((Avg $comp['ManiFest'].squeeze) - (Avg $t1c.squeeze)), ((Avg $comp['ManiFest'].vgg) - (Avg $t1c.vgg))
"    WildSketch FSIM corrected = {0:N4}; ManiFest WildSketch FSIM = {1}" -f $t1c.FSIM[4], $comp['ManiFest'].FSIM[4]
""
"=== Table 2 ablation averages claimed in Sec 4.3 ==="
$S = @{
  S1 = @{ FSIM=@(0.9361,0.9533,0.9323,0.9520,0.9260); alex=@(0.1895,0.1492,0.2695,0.1300,0.2756); squeeze=@(0.2043,0.1734,0.3658,0.1347,0.4264); vgg=@(0.3680,0.3447,0.4500,0.3148,0.4162) }
  S4 = @{ FSIM=@(0.9562,0.9721,0.9801,0.9613,0.9421); alex=@(0.1182,0.1131,0.1352,0.1055,0.2098); squeeze=@(0.1247,0.1321,0.1633,0.1181,0.3390); vgg=@(0.2504,0.2274,0.2813,0.2816,0.3759) }
  S6 = @{ FSIM=@(0.9613,0.9738,0.9864,0.9632,0.9494); alex=@(0.1108,0.1098,0.1151,0.1022,0.2036); squeeze=@(0.1185,0.1175,0.1450,0.1102,0.3337); vgg=@(0.2332,0.2219,0.2590,0.2771,0.3723) }
}
"  S4 vs S1: FSIM {0:+0.0000} (paper 0.0224) | alex {1:N4} (0.0664) | squeeze {2:N4} (0.0855) | vgg {3:N4} (paper 0.0854)" -f ((Avg $S.S4.FSIM)-(Avg $S.S1.FSIM)), ((Avg $S.S1.alex)-(Avg $S.S4.alex)), ((Avg $S.S1.squeeze)-(Avg $S.S4.squeeze)), ((Avg $S.S1.vgg)-(Avg $S.S4.vgg))
"  S6 vs S4: FSIM {0:+0.0000} (paper 0.0045) | alex {1:N4} (0.0081) | squeeze {2:N4} (0.0105) | vgg {3:N4} (paper 0.0206)" -f ((Avg $S.S6.FSIM)-(Avg $S.S4.FSIM)), ((Avg $S.S4.alex)-(Avg $S.S6.alex)), ((Avg $S.S4.squeeze)-(Avg $S.S6.squeeze)), ((Avg $S.S4.vgg)-(Avg $S.S6.vgg))
"  S6 row == Table 1 GLAS row: " + ((($S.S6.FSIM -join ',') -eq ($t1.FSIM -join ',')) -and (($S.S6.alex -join ',') -eq ($t1.alex -join ',')) -and (($S.S6.squeeze -join ',') -eq ($t1.squeeze -join ',')) -and (($S.S6.vgg -join ',') -eq ($t1.vgg -join ',')))
""
"=== Table 3 loss ablation averages claimed in Sec 4.4 ==="
$S4p = @{ FSIM=@(0.9499,0.9633,0.9726,0.9579,0.9330); alex=@(0.1203,0.1193,0.1477,0.1083,0.2193); squeeze=@(0.1310,0.1367,0.1720,0.1260,0.3421); vgg=@(0.2784,0.2381,0.2933,0.3021,0.3854) }
$S6p = @{ FSIM=@(0.9582,0.9724,0.9842,0.9610,0.9426); alex=@(0.1159,0.1121,0.1237,0.1197,0.2105); squeeze=@(0.1216,0.1178,0.1481,0.1108,0.3394); vgg=@(0.2428,0.2230,0.2601,0.2796,0.3762) }
"  S4' vs S4: FSIM drop {0:N4} (paper 0.0072) | alex {1:N4} (0.0066) | squeeze {2:N4} (0.0061) | vgg {3:N4} (0.0161)" -f ((Avg $S.S4.FSIM)-(Avg $S4p.FSIM)), ((Avg $S4p.alex)-(Avg $S.S4.alex)), ((Avg $S4p.squeeze)-(Avg $S.S4.squeeze)), ((Avg $S4p.vgg)-(Avg $S.S4.vgg))
"  S6' vs S6: FSIM drop {0:N4} (paper 0.0025) | alex {1:N4} (0.0081) | squeeze {2:N4} (0.0026) | vgg {3:N4} (paper 0.0056)" -f ((Avg $S.S6.FSIM)-(Avg $S6p.FSIM)), ((Avg $S6p.alex)-(Avg $S.S6.alex)), ((Avg $S6p.squeeze)-(Avg $S.S6.squeeze)), ((Avg $S6p.vgg)-(Avg $S.S6.vgg))
""
"=== Table 4 N1 -> N3 (Sec 4.5: FSIM avg decrease 0.0036; LPIPS avg increase 0.0198, 0.0164, 0.0312) ==="
foreach ($m in 'FSIM','alex','squeeze','vgg') {
  $n1 = $t4[$m] | ForEach-Object { $_[0] }; $n3 = $t4[$m] | ForEach-Object { $_[2] }
  if ($m -eq 'FSIM') { "  {0,-8} N1-N3 avg = {1:N4}" -f $m, ((Avg $n1) - (Avg $n3)) } else { "  {0,-8} N3-N1 avg = {1:N4}" -f $m, ((Avg $n3) - (Avg $n1)) }
}
""
"=== Table 5 complexity ==="
"  GLAS(S6) 163.9M vs ManiFest 163M; testing time 0.15s vs CFS-FGP 0.08s (text claims, not recomputed)"
