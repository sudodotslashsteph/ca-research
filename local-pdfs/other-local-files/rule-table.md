# All 256 elementary rules by damage propagation

One row per Wolfram rule. The first failure is the earliest time at which **some** initial row and single flipped site give a counterexample on the infinite line. A dash means the guarantee holds for every row, source, and time. In the CSV this field is empty. [Download CSV](rule-table.csv).

| Class | Guarantee for every run | Rules |
|---|---|---:|
| Exact | Reached and changed sites coincide | 10 |
| Contains damage | Every changed site has a path. Some reached sites can stay unchanged. | 22 |
| Guarantees damage | Every reached site changes. Some changed sites can lack a path. | 66 |
| Neither | Both directions admit counterexamples, possibly in different runs. | 158 |

Blue outlines in the [illustrated note](damage-propagation.pdf) identify sites reached through isolated-input sensitivities on the original run. Orange fills there mark sites where the two runs differ. At times 0 and 1 the two sets coincide for every rule.

**★ Rules 35, 49, 59, and 115** first change a site without a path at time 3. Each already reaches an unchanged site at time 2. They are related by reflection and global bit-complement conjugacy.

| Rule | Class | First damage without a path | First path without damage |
|---:|---|---:|---:|
| 0 | Exact | — | — |
| 1 | Guarantees damage | 2 | — |
| 2 | Guarantees damage | 2 | — |
| 3 | Guarantees damage | 2 | — |
| 4 | Exact | — | — |
| 5 | Guarantees damage | 2 | — |
| 6 | Neither | 2 | 2 |
| 7 | Guarantees damage | 2 | — |
| 8 | Contains damage | — | 2 |
| 9 | Neither | 2 | 2 |
| 10 | Guarantees damage | 2 | — |
| 11 | Neither | 2 | 2 |
| 12 | Guarantees damage | 2 | — |
| 13 | Guarantees damage | 2 | — |
| 14 | Neither | 2 | 2 |
| 15 | Exact | — | — |
| 16 | Guarantees damage | 2 | — |
| 17 | Guarantees damage | 2 | — |
| 18 | Neither | 2 | 2 |
| 19 | Guarantees damage | 2 | — |
| 20 | Neither | 2 | 2 |
| 21 | Guarantees damage | 2 | — |
| 22 | Neither | 2 | 2 |
| 23 | Guarantees damage | 2 | — |
| 24 | Neither | 2 | 2 |
| 25 | Neither | 2 | 2 |
| 26 | Neither | 2 | 2 |
| 27 | Neither | 2 | 2 |
| 28 | Neither | 2 | 2 |
| 29 | Neither | 2 | 2 |
| 30 | Neither | 2 | 2 |
| 31 | Guarantees damage | 2 | — |
| 32 | Guarantees damage | 2 | — |
| 33 | Neither | 2 | 2 |
| 34 | Guarantees damage | 2 | — |
| 35 ★ | Neither | 3 | 2 |
| 36 | Contains damage | — | 2 |
| 37 | Neither | 2 | 2 |
| 38 | Neither | 2 | 2 |
| 39 | Neither | 2 | 2 |
| 40 | Neither | 2 | 2 |
| 41 | Neither | 2 | 2 |
| 42 | Guarantees damage | 2 | — |
| 43 | Neither | 2 | 2 |
| 44 | Neither | 2 | 2 |
| 45 | Neither | 2 | 2 |
| 46 | Neither | 2 | 2 |
| 47 | Neither | 2 | 2 |
| 48 | Guarantees damage | 2 | — |
| 49 ★ | Neither | 3 | 2 |
| 50 | Guarantees damage | 2 | — |
| 51 | Exact | — | — |
| 52 | Neither | 2 | 2 |
| 53 | Neither | 2 | 2 |
| 54 | Contains damage | — | 2 |
| 55 | Guarantees damage | 2 | — |
| 56 | Neither | 2 | 2 |
| 57 | Contains damage | — | 2 |
| 58 | Neither | 2 | 2 |
| 59 ★ | Neither | 3 | 2 |
| 60 | Contains damage | — | 2 |
| 61 | Neither | 2 | 2 |
| 62 | Neither | 2 | 2 |
| 63 | Guarantees damage | 2 | — |
| 64 | Contains damage | — | 2 |
| 65 | Neither | 2 | 2 |
| 66 | Neither | 2 | 2 |
| 67 | Neither | 2 | 2 |
| 68 | Guarantees damage | 2 | — |
| 69 | Guarantees damage | 2 | — |
| 70 | Neither | 2 | 2 |
| 71 | Neither | 2 | 2 |
| 72 | Neither | 2 | 2 |
| 73 | Neither | 2 | 2 |
| 74 | Neither | 2 | 2 |
| 75 | Neither | 2 | 2 |
| 76 | Guarantees damage | 2 | — |
| 77 | Guarantees damage | 2 | — |
| 78 | Neither | 2 | 2 |
| 79 | Guarantees damage | 2 | — |
| 80 | Guarantees damage | 2 | — |
| 81 | Neither | 2 | 2 |
| 82 | Neither | 2 | 2 |
| 83 | Neither | 2 | 2 |
| 84 | Neither | 2 | 2 |
| 85 | Exact | — | — |
| 86 | Neither | 2 | 2 |
| 87 | Guarantees damage | 2 | — |
| 88 | Neither | 2 | 2 |
| 89 | Neither | 2 | 2 |
| 90 | Contains damage | — | 2 |
| 91 | Neither | 2 | 2 |
| 92 | Neither | 2 | 2 |
| 93 | Guarantees damage | 2 | — |
| 94 | Neither | 2 | 2 |
| 95 | Guarantees damage | 2 | — |
| 96 | Neither | 2 | 2 |
| 97 | Neither | 2 | 2 |
| 98 | Neither | 2 | 2 |
| 99 | Contains damage | — | 2 |
| 100 | Neither | 2 | 2 |
| 101 | Neither | 2 | 2 |
| 102 | Contains damage | — | 2 |
| 103 | Neither | 2 | 2 |
| 104 | Neither | 2 | 2 |
| 105 | Contains damage | — | 2 |
| 106 | Neither | 2 | 2 |
| 107 | Neither | 2 | 2 |
| 108 | Contains damage | — | 2 |
| 109 | Neither | 2 | 2 |
| 110 | Neither | 2 | 2 |
| 111 | Neither | 2 | 2 |
| 112 | Guarantees damage | 2 | — |
| 113 | Neither | 2 | 2 |
| 114 | Neither | 2 | 2 |
| 115 ★ | Neither | 3 | 2 |
| 116 | Neither | 2 | 2 |
| 117 | Neither | 2 | 2 |
| 118 | Neither | 2 | 2 |
| 119 | Guarantees damage | 2 | — |
| 120 | Neither | 2 | 2 |
| 121 | Neither | 2 | 2 |
| 122 | Neither | 2 | 2 |
| 123 | Neither | 2 | 2 |
| 124 | Neither | 2 | 2 |
| 125 | Neither | 2 | 2 |
| 126 | Neither | 2 | 2 |
| 127 | Guarantees damage | 2 | — |
| 128 | Guarantees damage | 2 | — |
| 129 | Neither | 2 | 2 |
| 130 | Neither | 2 | 2 |
| 131 | Neither | 2 | 2 |
| 132 | Neither | 2 | 2 |
| 133 | Neither | 2 | 2 |
| 134 | Neither | 2 | 2 |
| 135 | Neither | 2 | 2 |
| 136 | Guarantees damage | 2 | — |
| 137 | Neither | 2 | 2 |
| 138 | Neither | 2 | 2 |
| 139 | Neither | 2 | 2 |
| 140 | Neither | 2 | 2 |
| 141 | Neither | 2 | 2 |
| 142 | Neither | 2 | 2 |
| 143 | Neither | 2 | 2 |
| 144 | Neither | 2 | 2 |
| 145 | Neither | 2 | 2 |
| 146 | Neither | 2 | 2 |
| 147 | Contains damage | — | 2 |
| 148 | Neither | 2 | 2 |
| 149 | Neither | 2 | 2 |
| 150 | Contains damage | — | 2 |
| 151 | Neither | 2 | 2 |
| 152 | Neither | 2 | 2 |
| 153 | Contains damage | — | 2 |
| 154 | Neither | 2 | 2 |
| 155 | Neither | 2 | 2 |
| 156 | Contains damage | — | 2 |
| 157 | Neither | 2 | 2 |
| 158 | Neither | 2 | 2 |
| 159 | Neither | 2 | 2 |
| 160 | Guarantees damage | 2 | — |
| 161 | Neither | 2 | 2 |
| 162 | Guarantees damage | 2 | — |
| 163 | Neither | 2 | 2 |
| 164 | Neither | 2 | 2 |
| 165 | Contains damage | — | 2 |
| 166 | Neither | 2 | 2 |
| 167 | Neither | 2 | 2 |
| 168 | Guarantees damage | 2 | — |
| 169 | Neither | 2 | 2 |
| 170 | Exact | — | — |
| 171 | Guarantees damage | 2 | — |
| 172 | Neither | 2 | 2 |
| 173 | Neither | 2 | 2 |
| 174 | Neither | 2 | 2 |
| 175 | Guarantees damage | 2 | — |
| 176 | Guarantees damage | 2 | — |
| 177 | Neither | 2 | 2 |
| 178 | Guarantees damage | 2 | — |
| 179 | Guarantees damage | 2 | — |
| 180 | Neither | 2 | 2 |
| 181 | Neither | 2 | 2 |
| 182 | Neither | 2 | 2 |
| 183 | Neither | 2 | 2 |
| 184 | Neither | 2 | 2 |
| 185 | Neither | 2 | 2 |
| 186 | Guarantees damage | 2 | — |
| 187 | Guarantees damage | 2 | — |
| 188 | Neither | 2 | 2 |
| 189 | Neither | 2 | 2 |
| 190 | Neither | 2 | 2 |
| 191 | Guarantees damage | 2 | — |
| 192 | Guarantees damage | 2 | — |
| 193 | Neither | 2 | 2 |
| 194 | Neither | 2 | 2 |
| 195 | Contains damage | — | 2 |
| 196 | Neither | 2 | 2 |
| 197 | Neither | 2 | 2 |
| 198 | Contains damage | — | 2 |
| 199 | Neither | 2 | 2 |
| 200 | Guarantees damage | 2 | — |
| 201 | Contains damage | — | 2 |
| 202 | Neither | 2 | 2 |
| 203 | Neither | 2 | 2 |
| 204 | Exact | — | — |
| 205 | Guarantees damage | 2 | — |
| 206 | Neither | 2 | 2 |
| 207 | Guarantees damage | 2 | — |
| 208 | Neither | 2 | 2 |
| 209 | Neither | 2 | 2 |
| 210 | Neither | 2 | 2 |
| 211 | Neither | 2 | 2 |
| 212 | Neither | 2 | 2 |
| 213 | Neither | 2 | 2 |
| 214 | Neither | 2 | 2 |
| 215 | Neither | 2 | 2 |
| 216 | Neither | 2 | 2 |
| 217 | Neither | 2 | 2 |
| 218 | Neither | 2 | 2 |
| 219 | Contains damage | — | 2 |
| 220 | Neither | 2 | 2 |
| 221 | Guarantees damage | 2 | — |
| 222 | Neither | 2 | 2 |
| 223 | Exact | — | — |
| 224 | Guarantees damage | 2 | — |
| 225 | Neither | 2 | 2 |
| 226 | Neither | 2 | 2 |
| 227 | Neither | 2 | 2 |
| 228 | Neither | 2 | 2 |
| 229 | Neither | 2 | 2 |
| 230 | Neither | 2 | 2 |
| 231 | Neither | 2 | 2 |
| 232 | Guarantees damage | 2 | — |
| 233 | Neither | 2 | 2 |
| 234 | Guarantees damage | 2 | — |
| 235 | Neither | 2 | 2 |
| 236 | Guarantees damage | 2 | — |
| 237 | Neither | 2 | 2 |
| 238 | Guarantees damage | 2 | — |
| 239 | Contains damage | — | 2 |
| 240 | Exact | — | — |
| 241 | Guarantees damage | 2 | — |
| 242 | Guarantees damage | 2 | — |
| 243 | Guarantees damage | 2 | — |
| 244 | Neither | 2 | 2 |
| 245 | Guarantees damage | 2 | — |
| 246 | Neither | 2 | 2 |
| 247 | Guarantees damage | 2 | — |
| 248 | Guarantees damage | 2 | — |
| 249 | Neither | 2 | 2 |
| 250 | Guarantees damage | 2 | — |
| 251 | Guarantees damage | 2 | — |
| 252 | Guarantees damage | 2 | — |
| 253 | Contains damage | — | 2 |
| 254 | Guarantees damage | 2 | — |
| 255 | Exact | — | — |

## Depth-three witnesses

Each seven-bit word supplies the full three-step backward cone of its middle cell. Flip the listed initial bit (index 0 is leftmost). At time 3 the middle output changes without a baseline-sensitive path.

| Rule | Initial word | Flip index |
|---:|---|---:|
| 35 | `0110001` | 4 |
| 49 | `1000110` | 2 |
| 59 | `0001110` | 4 |
| 115 | `0111000` | 2 |

The finite witnesses establish failure. The [proof record](proof-record/) establishes the all-time guarantees. See the [audited membership sets and certificates](checks/classification-results.json) and [reproduction instructions](README.md#reproduce).
