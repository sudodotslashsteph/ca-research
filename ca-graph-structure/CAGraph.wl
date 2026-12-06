(* ::Package:: *)
(* CA Graph DataStructure: Wolfram Language port.  Steph Prime, 2025-2026.  MIT licence. *)

ClearAll["CA*", "ca*"];

caRuleBit[r_Integer, code_Integer] := BitGet[r, code];
caInCone[{t_, f_}] := Abs[f] <= t;
(* background row value at each step: 0 for even rules; odd rules turn 000 into 1, so it can flicker *)
caBackground[r_, T_] := NestList[caRuleBit[r, 7 #] &, 0, T];

CAGraphGenerate[r_Integer /; 0 <= r <= 255, T_Integer?NonNegative] := Module[
  {nodes = <||>, bg = caBackground[r, T], get, pl, pm, pr, code, esc},
  (* a parent outside generation t-1 is an implied node carrying the background value *)
  get[t_, f_] := Lookup[nodes, Key[{t, f}],
    <|"t" -> t, "f" -> f, "Value" -> bg[[t + 1]], "IsImplied" -> True, "ESC" -> 0, "Virtual" -> True|>];
  nodes[{0, 0}] = <|"t" -> 0, "f" -> 0, "Value" -> 1, "Rule" -> r,
     "IsCenter" -> True, "IsImplied" -> False, "IsMarkable" -> False,
     "ProducedBy" -> 0, "ESC" -> 0, "Parents" -> {}|>;
  Do[
   pl = get[t - 1, f - 1]; pm = get[t - 1, f]; pr = get[t - 1, f + 1];
   code = 4 pl["Value"] + 2 pm["Value"] + pr["Value"];
   esc = Which[
     f == 0, 0,
     f < 0, If[pr["Value"] == 1 && ! pr["IsImplied"], pr["ESC"] + 1, 0],
     True, If[pl["Value"] == 1 && ! pl["IsImplied"], pl["ESC"] + 1, 0]];
   nodes[{t, f}] = <|"t" -> t, "f" -> f, "Value" -> caRuleBit[r, code], "Rule" -> r,
     "IsCenter" -> f == 0,
     "IsImplied" -> Abs[f] >= 2 t + 1,                 (* exactly as in the 2025 spec *)
     "IsMarkable" -> AnyTrue[{pl, pm, pr}, ! #["IsImplied"] &],
     "ProducedBy" -> code, "ESC" -> esc,
     "Parents" -> {{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}}|>,
   {t, 1, T}, {f, -t, t}];
  nodes = Association@KeyValueMap[
     #1 -> Append[#2, "IsParent" -> AnyTrue[{#1 + {1, -1}, #1 + {1, 0}, #1 + {1, 1}},
          TrueQ[Lookup[nodes, Key[#], <||>]["IsMarkable"]] &]] &, nodes];
  CAGraphData[<|"Rule" -> r, "T" -> T, "Background" -> bg, "Nodes" -> nodes|>]];

CANode[CAGraphData[d_], {t_, f_}] := d["Nodes"][{t, f}];
CAGeneration[CAGraphData[d_], t_] := Table[d["Nodes"][{t, f}], {f, -t, t}];
CASiblings[CAGraphData[d_], {t_, f_}] := Select[{{t, f - 1}, {t, f + 1}}, caInCone];

CAValueArray[CAGraphData[d_]] := With[{T = d["T"]},
   Table[If[Abs[f] <= t, d["Nodes"][{t, f}]["Value"], d["Background"][[t + 1]]], {t, 0, T}, {f, -T, T}]];
CAPropertyArray[CAGraphData[d_], prop_, outside_: 0] := With[{T = d["T"]},
   Table[If[Abs[f] <= t, d["Nodes"][{t, f}][prop], outside], {t, 0, T}, {f, -T, T}]];

(* which parents, flipped alone, would flip this node?  {left, middle, right} *)
caSensitive[r_, code_] := Table[caRuleBit[r, code] != caRuleBit[r, BitXor[code, 2^k]], {k, {2, 1, 0}}];
CASensitiveParents[CAGraphData[d_], {t_, f_}] /; t > 0 && Abs[f] <= t :=
  Select[Pick[{{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}},
     caSensitive[d["Rule"], d["Nodes"][{t, f}]["ProducedBy"]]], caInCone];
CASensitiveParents[_, _] := {};

(* backward: all ancestors, or only those joined by sensitive edges *)
CAAncestors[g_CAGraphData, {t_, f_}, sensitiveOnly_: False] := Module[{front = {{t, f}}, all = {{t, f}}},
  While[front =!= {} && front[[1, 1]] > 0,
   front = Union @@ (If[sensitiveOnly, CASensitiveParents[g, #],
          Select[{# + {-1, -1}, # + {-1, 0}, # + {-1, 1}}, caInCone]] & /@ front);
   all = Join[all, front]];
  all];

(* forward: cells reachable from a source node along sensitive edges *)
CAReachable[g : CAGraphData[d_], src_: {0, 0}] := Module[{reach = {src}, cur = {src}},
  Do[cur = Select[Table[{t, f}, {f, -t, t}], IntersectingQ[CASensitiveParents[g, #], cur] &];
   reach = Join[reach, cur], {t, src[[1]] + 1, d["T"]}];
  reach];

CAToGraph[g : CAGraphData[d_], Tmax_: 6] := Module[{verts, edges, sens},
  verts = Flatten[Table[{t, f}, {t, 0, Tmax}, {f, -t, t}], 1];
  edges = Flatten[Table[DirectedEdge[#, {t, f}] & /@ Select[{{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}}, caInCone],
     {t, 1, Tmax}, {f, -t, t}]];
  sens = Flatten[Table[DirectedEdge[#, {t, f}] & /@ CASensitiveParents[g, {t, f}], {t, 1, Tmax}, {f, -t, t}]];
  Graph[verts, edges,
   VertexCoordinates -> ({#[[2]], -#[[1]]} & /@ verts),
   VertexStyle -> (# -> If[d["Nodes"][#]["Value"] == 1, Black, White] & /@ verts),
   VertexSize -> 0.35,
   EdgeStyle -> Join[(# -> Directive[Red, Thick] & /@ sens), (# -> GrayLevel[0.8] & /@ Complement[edges, sens])],
   ImageSize -> 500]];

CAHighlight[g : CAGraphData[d_], cells_, color_: Red] := With[{T = d["T"], arr = CAValueArray[g]},
  ArrayPlot[arr, ColorRules -> {1 -> GrayLevel[0.75], 0 -> White},
   Epilog -> {color, Opacity[0.7], Rectangle[{#[[2]] + T, T - #[[1]]}, {#[[2]] + T + 1, T - #[[1]] + 1}] & /@ cells},
   Frame -> False, ImageSize -> 400]];

CATextView[CAGraphData[d_], Tmax_] := Column[Table[
    StringJoin["t=", IntegerString[t, 10, 2], ": ", StringRepeat[" ", Tmax - t],
     Table[With[{n = d["Nodes"][{t, f}]}, Which[
        n["IsImplied"], If[n["Value"] == 1, "I", "\[CenterDot]"],
        n["IsMarkable"], If[n["Value"] == 1, "\:2588", " "],
        True, If[n["Value"] == 1, "\:2593", "\:2591"]]], {f, -t, t}]], {t, 0, Tmax}],
   BaseStyle -> {FontFamily -> "Courier New"}];

CAGenerationStats[g_CAGraphData, t_] := With[{gen = CAGeneration[g, t]},
  <|"t" -> t, "Total" -> Length[gen], "Active" -> Count[gen, _?(#["Value"] == 1 &)],
   "Implied" -> Count[gen, _?(#["IsImplied"] &)], "Markable" -> Count[gen, _?(#["IsMarkable"] &)],
   "Parent" -> Count[gen, _?(#["IsParent"] &)],
   "Density" -> N[Count[gen, _?(#["Value"] == 1 &)]/Length[gen]]|>];

CAMarkableWidth[g_CAGraphData, t_] := With[{m = Select[CAGeneration[g, t], #["IsMarkable"] &][[All, "f"]]},
   If[m === {}, 0, Max[m] - Min[m] + 1]];

(* number of strictly causal parents of a node (0-3), counting implied parents at the edges too *)
CACausalDegree[CAGraphData[d_], {t_, f_}] /; t > 0 := Count[caSensitive[d["Rule"], d["Nodes"][{t, f}]["ProducedBy"]], True];
CACausalDegree[_, _] := 0;

(* flip one node and recompute everything downstream of it; returns the cells whose value changed *)
CAImpact[CAGraphData[d_], {t0_, f0_}] := Module[{T = d["T"], r = d["Rule"], bg = d["Background"], v, val},
  v = Association[KeyValueMap[#1 -> #2["Value"] &, d["Nodes"]]];
  v[{t0, f0}] = 1 - v[{t0, f0}];
  val[t_, f_] := Lookup[v, Key[{t, f}], bg[[t + 1]]];
  Do[v[{t, f}] = BitGet[r, 4 val[t - 1, f - 1] + 2 val[t - 1, f] + val[t - 1, f + 1]], {t, t0 + 1, T}, {f, -t, t}];
  Select[Keys[v], v[#] =!= d["Nodes"][#]["Value"] &]];
