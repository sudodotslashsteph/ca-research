(* ::Package:: *)
(* ECAMatrix.wl : the 256 elementary cellular automata as linear algebra over GF(2).
   Companion to the notebook "Which matrices make a cellular automaton?".
   Steph Prime, December 2026. MIT licence.
   The symbols p, q, r are used as the polynomial variables (left, centre, right), and x in polyRows. *)

ruleVector[r_Integer] := Reverse[IntegerDigits[r, 2, 8]];
vectorRule[v_List] := FromDigits[Reverse[v], 2];
S2 = {{1, 0}, {1, 1}};
S8 = KroneckerProduct[S2, S2, S2];
monomials = Table[Times @@ Pick[{p, q, r}, IntegerDigits[m, 2, 3], 1], {m, 0, 7}];
anf[r_Integer] := Mod[S8 . ruleVector[r], 2];
anfPoly[r_Integer] := anf[r] . monomials;
anfDegree[r_Integer] := Max[Total /@ IntegerDigits[Flatten[Position[anf[r], 1]] - 1, 2, 3], -1];
basisRules = AssociationThread[monomials, vectorRule /@ Transpose[S8]];
mirrorCode[c_] := FromDigits[Reverse[IntegerDigits[c, 2, 3]], 2];
Pm = Table[Boole[i - 1 == mirrorCode[j - 1]], {i, 8}, {j, 8}];
J8 = Reverse[IdentityMatrix[8]];
Cc = ArrayFlatten[{{J8, ConstantArray[1, {8, 1}]}, {ConstantArray[0, {1, 8}], 1}}];
mirrorRule[r_] := vectorRule[Pm . ruleVector[r]];
complementRule[r_] := vectorRule[Most[Mod[Cc . Append[ruleVector[r], 1], 2]]];
ruleOrbit[r_] := Union[{r, mirrorRule[r], complementRule[r], mirrorRule[complementRule[r]]}];
affineRules = Select[Range[0, 255], anfDegree[#] <= 1 &];
ringMatrix[r_Integer, n_Integer] := With[{a = anf[r]},
   Table[Mod[a[[5]] Boole[j == Mod[i - 2, n] + 1] + a[[3]] Boole[j == i] + a[[2]] Boole[j == Mod[i, n] + 1], 2], {i, n}, {j, n}]];
gf2Power[M_, t_] := Fold[Mod[#1 . #2, 2] &, IdentityMatrix[Length[M]], ConstantArray[M, t]];
polyRows[poly_, T_] := Table[With[{c = CoefficientList[PolynomialMod[poly^t, 2], x]},
     PadRight[PadLeft[c, Length[c] + T - t], 2 T + 1]], {t, 0, T}];
step[r_, row_] := CellularAutomaton[r, row, {{1}}][[1]];
linearQ[r_] := With[{a = RandomInteger[1, 20], b = RandomInteger[1, 20]}, step[r, BitXor[a, b]] == BitXor[step[r, a], step[r, b]]];
stateMatrix[r_Integer, n_Integer] := SparseArray[
   Table[{FromDigits[step[r, IntegerDigits[s, 2, n]], 2] + 1, s + 1} -> 1, {s, 0, 2^n - 1}], {2^n, 2^n}];
ruleStepVectors[r_, {pv_, qv_, rv_}] := With[{a = anf[r]},
   Mod[a[[1]] + a[[2]] rv + a[[3]] qv + a[[4]] qv rv + a[[5]] pv + a[[6]] pv rv + a[[7]] pv qv + a[[8]] pv qv rv, 2]];
moebius[v_List, n_Integer] := Module[{a = ArrayReshape[v, ConstantArray[2, n]]},
   Do[a = Transpose[Mod[S2 . a, 2], RotateLeft[Range[n]]], {n}]; Flatten[a]];
centreANF[r_Integer, t_Integer] := Module[{n = 2 t + 1, row},
   row = Transpose[Tuples[{0, 1}, n]];
   Do[row = Table[ruleStepVectors[r, row[[i - 1 ;; i + 1]]], {i, 2, Length[row] - 1}], {t}];
   moebius[First[row], n]];
anfStats[coeffs_List] := With[{ms = Flatten[Position[coeffs, 1]] - 1},
   <|"Terms" -> Length[ms], "Degree" -> If[ms === {}, -1, Max[DigitCount[ms, 2, 1]]]|>];
dRule[r_, c_, k_] := BitXor[BitGet[r, c], BitGet[r, BitXor[c, 2^k]]];
jacobian[r_Integer, row_List] := With[{n = Length[row]},
   SparseArray[Flatten[Table[
      With[{c = 4 row[[Mod[i - 2, n] + 1]] + 2 row[[i]] + row[[Mod[i, n] + 1]]},
       {{i, Mod[i - 2, n] + 1} -> dRule[r, c, 2], {i, i} -> dRule[r, c, 1], {i, Mod[i, n] + 1} -> dRule[r, c, 0]}], {i, n}]], {n, n}]];
damageTriple[r_Integer, row0_List, src_Integer, T_Integer] := Module[{orig, flip, L = {}, R = {}, l, rr},
  orig = CellularAutomaton[r, row0, T];
  flip = CellularAutomaton[r, ReplacePart[row0, src -> 1 - row0[[src]]], T];
  l = rr = UnitVector[Length[row0], src];
  Do[AppendTo[L, l]; AppendTo[R, rr];
   With[{Jt = jacobian[r, orig[[t]]]}, l = Mod[Jt . l, 2]; rr = Unitize[Jt . rr]], {t, 1, T}];
  AppendTo[L, l]; AppendTo[R, rr];
  <|"D" -> BitXor[orig, flip], "L" -> Normal[L], "R" -> Normal[R]|>];
containsD = {0, 4, 8, 15, 36, 51, 54, 57, 60, 64, 85, 90, 99, 102, 105, 108, 147, 150, 153, 156, 165, 170, 195, 198, 201, 204, 219, 223, 239, 240, 253, 255};
guaranteesD = {0, 1, 2, 3, 4, 5, 7, 10, 12, 13, 15, 16, 17, 19, 21, 23, 31, 32, 34, 42, 48, 50, 51, 55, 63, 68, 69, 76, 77, 79, 80, 85, 87, 93, 95, 112, 119, 127, 128, 136, 160, 162, 168, 170, 171, 175, 176, 178, 179, 186, 187, 191, 192, 200, 204, 205, 207, 221, 223, 224, 232, 234, 236, 238, 240, 241, 242, 243, 245, 247, 248, 250, 251, 252, 254, 255};
damageClass[r_] := Which[MemberQ[containsD, r] && MemberQ[guaranteesD, r], "Exact", MemberQ[containsD, r], "Contains damage",
   MemberQ[guaranteesD, r], "Guarantees damage", True, "Neither"];
centrePermutiveQ[r_] := With[{a = anf[r]}, a[[3]] == 1 && a[[4]] == 0 && a[[7]] == 0 && a[[8]] == 0];
unateQ[r_] := AllTrue[{0, 1, 2}, Function[k, ! SubsetQ[
     Union[Table[BitGet[r, BitOr[c, 2^k]] - BitGet[r, c], {c, Select[Range[0, 7], BitGet[#, k] == 0 &]}]], {-1, 1}]]];
tripleColors = <|"R" -> RGBColor[0.2, 0.5, 0.9], "L" -> RGBColor[0.4, 0.4, 0.4], "D" -> RGBColor[0.95, 0.5, 0.1]|>;
showTriple[r_, d_] := Row[Append[Table[Labeled[ArrayPlot[d[k], ColorRules -> {1 -> tripleColors[k], 0 -> White}, ImageSize -> 145],
      Style[k <> "(t)", 12]], {k, {"R", "L", "D"}}], Style["Rule " <> ToString[r], 14]], "  "];
