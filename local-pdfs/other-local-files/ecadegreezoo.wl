(* ::Package:: *)
(* ECADegreeZoo.wl : Algebraic degree growth across the 256 elementary cellular automata,
   the left-permutive split (Rule 30 vs Rule 45 vs Rule 180 / Rule 210), and
   the Nonlinear Freshman's Dream for Rule 180 and Keccak's chi (Rule 210).
   Companion to "The Algebraic Degree Zoo & a Nonlinear Freshman's Dream".
   Steph Prime & Gemini, December 2026. MIT licence. *)

(* Core GF(2) / ANF utilities (self-contained) *)
S2 = {{1, 0}, {1, 1}};
S8 = KroneckerProduct[S2, S2, S2];
monomials = Table[Times @@ Pick[{p, q, r}, IntegerDigits[m, 2, 3], 1], {m, 0, 7}];

ruleVector[r_Integer] := Reverse[IntegerDigits[r, 2, 8]];
vectorRule[v_List] := FromDigits[Reverse[v], 2];
anf[r_Integer] := Mod[S8 . ruleVector[r], 2];
anfPoly[r_Integer] := anf[r] . monomials;
anfDegree[r_Integer] := Max[Total /@ IntegerDigits[Flatten[Position[anf[r], 1]] - 1, 2, 3], -1];

(* Symmetries and the 88 equivalence classes *)
mirrorCode[c_Integer] := FromDigits[Reverse[IntegerDigits[c, 2, 3]], 2];
Pm = Table[Boole[i - 1 == mirrorCode[j - 1]], {i, 8}, {j, 8}];
J8 = Reverse[IdentityMatrix[8]];
Cc = ArrayFlatten[{{J8, ConstantArray[1, {8, 1}]}, {ConstantArray[0, {1, 8}], 1}}];
mirrorRule[r_Integer] := vectorRule[Pm . ruleVector[r]];
complementRule[r_Integer] := vectorRule[Most[Mod[Cc . Append[ruleVector[r], 1], 2]]];
ruleOrbit[r_Integer] := Union[{r, mirrorRule[r], complementRule[r], mirrorRule[complementRule[r]]}];
equivalenceReps = Union[First /@ ruleOrbit /@ Range[0, 255]];

(* Left-permutive rules: f(p, q, r) = p + h(q, r) — exact multiples of 15 *)
leftPermutiveQ[r_Integer] := With[{a = anf[r]}, a[[5]] == 1 && a[[6]] == 0 && a[[7]] == 0 && a[[8]] == 0];
leftPermutiveRules = Select[Range[0, 255], leftPermutiveQ];
leftPermutiveNonlinear = Select[leftPermutiveRules, anf[#][[4]] == 1 &];

(* Exact t-step centre-cell ANF via fast Mobius transform *)
ruleStepVectors[r_Integer, {pv_, qv_, rv_}] := With[{a = anf[r]},
   Mod[a[[1]] + a[[2]] rv + a[[3]] qv + a[[4]] qv rv + a[[5]] pv + a[[6]] pv rv + a[[7]] pv qv + a[[8]] pv qv rv, 2]];

moebius[v_List, n_Integer] := Module[{a = ArrayReshape[v, ConstantArray[2, n]]},
   Do[a = Transpose[Mod[S2 . a, 2], RotateLeft[Range[n]]], {n}];
   Flatten[a]];

centreANF[r_Integer, t_Integer] := Module[{n = 2 t + 1, row},
   row = Transpose[Tuples[{0, 1}, n]];
   Do[row = Table[ruleStepVectors[r, row[[i - 1 ;; i + 1]]], {i, 2, Length[row] - 1}], {t}];
   moebius[First[row], n]];

anfStats[coeffs_List, n_Integer] := Module[{ms = Flatten[Position[coeffs, 1]] - 1, degs, maxd, top},
   If[ms === {},
     <|"Terms" -> 0, "Degree" -> -1, "TopCount" -> 0, "TopMasks" -> {}|>,
     degs = DigitCount[ms, 2, 1];
     maxd = Max[degs];
     top = Pick[ms, degs, maxd];
     <|"Terms" -> Length[ms], "Degree" -> maxd, "TopCount" -> Length[top],
       "TopMasks" -> (IntegerDigits[#, 2, n] & /@ top)|>]];

centreStats[r_Integer, t_Integer] := anfStats[centreANF[r, t], 2 t + 1];

(* Closed-form Nonlinear Freshman's Dream for Rule 180 and Rule 210 at t = 2^k *)
rule180ClosedForm[xs_List] := With[{n = Length[xs]},
   Mod[xs[[1]] + (Times @@ xs[[2 ;; n - 1 ;; 2]]) (1 + xs[[n]]), 2]];

rule210ClosedForm[xs_List] := With[{n = Length[xs]},
   Mod[xs[[1]] + (Times @@ (1 + xs[[2 ;; n - 1 ;; 2]])) xs[[n]], 2]];

verifyRule180PowerOfTwo[k_Integer] := Module[{m = 2^k, n, inputs, sim, pred},
   n = 2 m + 1;
   inputs = Tuples[{0, 1}, n];
   sim = (CellularAutomaton[180, #, {{m}}][[1, m + 1]] & /@ inputs);
   pred = rule180ClosedForm /@ inputs;
   sim == pred];

(* Degree sequence across t = 1 .. tmax *)
degreeSequence[r_Integer, tmax_Integer: 5] := Table[centreStats[r, t]["Degree"], {t, 1, tmax}];
termSequence[r_Integer, tmax_Integer: 5] := Table[centreStats[r, t]["Terms"], {t, 1, tmax}];
