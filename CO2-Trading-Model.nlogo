;; Global variables available to all agents and procedures
globals [
  emission-variation      ;; Standard deviation for emission fluctuation (used with random-normal)
  credit-price            ;; Current market price of emission credits
  total-emissions         ;; Sum of emissions across all firms
  base-rate               ;; Base rate of emissions for each firm (depends on size)
]

;; Variables that belong to each turtle (firm)
turtles-own [
  firm-size               ;; Represents firm capacity or scale
  emission-cap            ;; Emission allowance (cap) for the firm
  emission-level          ;; Current emission level of the firm
  surplus                 ;; Emission credits available to sell
  deficit                 ;; Extra emissions that need to be offset
  credits-held            ;; Credits the firm currently owns
  money                   ;; Monetary resources of the firm
]

;; Initialize the emission plot
to initialize-plots
  set-current-plot "Average Emission Level"  ;; Select plot by name
  clear-plot                                  ;; Clear any existing data
end

;; Assign a base emission rate for each firm based on its size
to initialize-firm-attributes
  ask turtles [
    set base-rate firm-size * base-emission-rate
  ]
end

;; Setup the simulation environment
to setup
  clear-all
  set emission-variation 9                     ;; Define emission fluctuation level
  set credit-price 10                          ;; Initial market credit price

  setup-firms                                  ;; Create and place firms (turtles)
  initialize-firm-attributes                   ;; Set base-rate for emissions
  assign-caps-and-emissions                    ;; Assign caps and initialize emissions
  calculate-surplus-deficit                    ;; Compute surplus or deficit
  calculate-total-emissions                    ;; Sum total emissions
  update-colors                                ;; Color firms based on compliance
  update-labels                                ;; Label firms with Buy/Sell info
  reset-ticks
  initialize-plots                             ;; Clear and prepare plots
end

;; Create firms and lay them out in a grid
to setup-firms
  ask turtles [ ]  ;; No need to ask existing turtles

  let columns floor sqrt num-factories               ;; Number of columns in grid
  let rows ceiling (num-factories / columns)         ;; Rows needed based on columns

  let spacing 7                                      ;; Distance between each firm
  let margin 2.5                                     ;; Distance from screen edge

  let start-x (min-pxcor + margin)
  let start-y (max-pycor - margin)

  let i 0
  create-turtles num-factories [
    let col i mod columns                            ;; Column index
    let row floor (i / columns)                      ;; Row index

    let x start-x + (col * spacing)
    let y start-y - (row * spacing)

    ;; Keep turtles within boundaries
    if x > max-pxcor [ set x max-pxcor - margin ]
    if y < min-pycor [ set y min-pycor + margin ]

    setxy x y

    set firm-size random 10 + 1                      ;; Random firm size from 1 to 10
    set shape "factory"
    set size firm-size * 0.6
    set money 1000                                   ;; Initial money

    set i i + 1
  ]
end

;; Assign emission caps and initial levels
to assign-caps-and-emissions
  ask turtles [
    set emission-cap firm-size * cap-multiplier
    if emission-cap = 0 [ set emission-cap 1 ]       ;; Prevent division by zero
    set base-rate firm-size * base-emission-rate

    let base-emission firm-size * base-emission-rate
    let noise random-normal 0 emission-variation     ;; Add noise for variability
    set emission-level max list (base-emission + noise) 0  ;; No negative emissions
    set credits-held emission-cap                    ;; Start with enough credits
  ]
end

;; Calculate whether firm is over or under cap
to calculate-surplus-deficit
  ask turtles [
    let gap emission-cap - emission-level
    if gap > 0 [
      set surplus gap
      set deficit 0
    ]
    if gap <= 0 [
      set surplus 0
      set deficit abs gap
    ]
  ]
end

;; Visual cue: color firms red if over limit, green if under
to update-colors
  ask turtles [
    if emission-level > emission-cap [
      set color red
    ]
    if emission-level <= emission-cap [
      set color green
    ]
  ]
end

;; Total emissions across all firms
to calculate-total-emissions
  set total-emissions sum [emission-level] of turtles
end

;; Show surplus or deficit on the turtle label
to update-labels
  ask turtles [
    if emission-level > emission-cap [
      set label (word "Buy: " round deficit)
    ]
    if emission-level <= emission-cap [
      set label (word "Sell: " round surplus)
    ]
  ]
end

;; Trading: each buyer finds a seller and purchases credits
to trade-emissions
  let buyers turtles with [deficit > 0]
  let sellers turtles with [surplus > 0]

  ask n-of min list 5 (count buyers) buyers [       ;; Sample up to 5 buyers per tick
    let potential-seller max-one-of sellers [surplus]
    if potential-seller != nobody [
      let available-to-sell min (list [surplus] of potential-seller [credits-held] of potential-seller)
      let amount-traded min (list deficit available-to-sell)
      let cost amount-traded * credit-price

      if money >= cost and amount-traded > 0 [
        ;; Buyer reduces emissions and money
        set emission-level emission-level - amount-traded
        set deficit deficit - amount-traded
        set money money - cost

        ;; Seller increases emissions and money
        ask potential-seller [
          set emission-level emission-level + amount-traded
          set surplus surplus - amount-traded
          set money money + cost
        ]

        ;; Visualize the transaction
        create-link-from potential-seller [
          set color blue
          set thickness 0.3
        ]
        wait 0.5
      ]
    ]
  ]
end

;; Adjust market credit price based on demand/supply
to update-credit-price
  let demand sum [deficit] of turtles
  let supply sum [surplus] of turtles
  if supply > 0 [
    set credit-price 5 + (demand / supply) * 5
  ]
end

;; Main loop: run each tick
to go
  initialize-firm-attributes
  update-credit-price
  increase-emissions
  calculate-surplus-deficit
  trade-emissions
  calculate-total-emissions
  update-colors
  update-labels

  ;; Plot current mean emissions
  set-current-plot "Average Emission Level"
  plot (mean [emission-level] of turtles)

  tick

  ;; Stop simulation if all are compliant
  if all? turtles [emission-level <= emission-cap] [
    user-message "All firms are within their emission caps. Simulation stopped."
    stop
  ]
end

;; Emissions decay slightly, but also increase stochastically
to increase-emissions
  ask turtles [
    set emission-level emission-level * 0.85         ;; Decay by 15% (natural reduction)
    let emission-increase random-normal (base-rate * 0.1) emission-variation
    set emission-increase max list emission-increase 0
    set emission-level emission-level + emission-increase
    if emission-level < 0 [ set emission-level 0 ]
  ]
end
@#$#@#$#@
GRAPHICS-WINDOW
223
21
664
463
-1
-1
11.703
1
10
1
1
1
0
1
1
1
-18
18
-18
18
0
0
1
ticks
30.0

BUTTON
13
37
76
70
setup
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
87
37
176
70
go forever
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
210
522
382
555
num-factories
num-factories
10
30
10.0
1
1
NIL
HORIZONTAL

PLOT
677
32
877
182
Average Emission Level
Ticks
Average Emission
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"Average" 1.0 0 -5298144 true "" "plot mean [emission-level] of turtles"

SLIDER
15
91
187
124
num-factories
num-factories
5
50
10.0
1
1
NIL
HORIZONTAL

MONITOR
676
193
880
238
Total Emissions
total-emissions
17
1
11

MONITOR
679
258
760
303
Average E.L
mean [emission-level] of turtles
17
1
11

MONITOR
787
258
866
303
Credit price
Credit-price
17
1
11

SLIDER
17
152
189
185
cap-multiplier
cap-multiplier
5
25
16.0
1
1
NIL
HORIZONTAL

SLIDER
15
205
187
238
base-emission-rate
base-emission-rate
5
25
20.0
1
1
NIL
HORIZONTAL

MONITOR
681
308
753
353
Maximum
max [emission-level] of turtles
17
1
11

MONITOR
786
306
866
351
Minimun
min [emission-level] of turtles
17
1
11

MONITOR
681
360
757
405
Median
median [emission-level] of turtles
17
1
11

MONITOR
783
358
864
403
S.D
standard-deviation [emission-level] of turtles
17
1
11

@#$#@#$#@
## WHAT IS IT?

This model simulates a CO₂ emissions trading market where firms are assigned emission caps. Firms that emit less than their cap can sell their surplus credits, while those that exceed their cap must buy credits to comply. The model explores how emissions trading helps regulate pollution and maintain overall emissions below a certain threshold. It highlights how market-based mechanisms can be used to control industrial emissions.


## HOW IT WORKS

Each turtle in the model represents a firm that produces emissions based on its size. Firms are assigned emission caps proportional to their size. At every time step:

Firms' emissions naturally decay but also increase based on a random factor.

Surplus or deficit is calculated by comparing current emissions with the cap.

Firms with deficits try to buy credits from firms with surpluses.

Credit price is dynamically adjusted based on market demand and supply.

A trade is visualized with a link between the buyer and seller.

The simulation stops when all firms comply with their caps.



## HOW TO USE IT

Sliders:

num-factories: Sets the number of firms in the model.

base-emission-rate: Sets the baseline emission per unit of firm size.

cap-multiplier: Controls how strict the emission caps are.

Buttons:

setup: Initializes the model (creates firms, sets emissions and caps).

go: Runs the simulation continuously until all firms are compliant.

Plot:

"Average Emission Level": Displays the mean emission level across all firms over time.

Each firm is shown as a green (compliant) or red (non-compliant) factory icon. Labels above them indicate how many credits they want to buy or sell.

## THINGS TO NOTICE

Observe how the number of non-compliant (red) firms changes over time.

Watch the average emission level drop as firms trade credits.

Notice the behavior of the credit price and how it reacts to demand and supply.

See how large firms may dominate the trading process due to their size and higher emissions.
## THINGS TO TRY

Increase the base-emission-rate and observe how quickly emissions rise.

Decrease the cap-multiplier to make the caps stricter and see how that affects trading.

Set num-factories to a high number to observe system-wide dynamics in a more complex market.

Run the model multiple times and observe the role of randomness in outcomes.

## EXTENDING THE MODEL

Here are some possible improvements:

Introduce government intervention (e.g., subsidies or penalties).

Add firm learning or adaptation strategies over time.

Model long-term investment in green technology to reduce base emissions.

Include spatial effects (pollution diffusion) or externalities.

Allow for banking or borrowing of credits across ticks.
## NETLOGO FEATURES

Uses random-normal to simulate real-world emission variation.

Dynamic creation of links (with create-link-from) visualizes trading transactions.

Employs custom color and label updates to communicate firm states clearly.

Utilizes sliders and plots to enable an interactive interface for experimentation.
## RELATED MODELS
Pollution (Models Library > Curricular Models > Pollution)

Wealth Distribution (for market dynamics)

Erosion (for resource overuse and regulation)

Wolf Sheep Predation (demonstrates feedback systems and regulation)
## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

factory
false
0
Rectangle -7500403 true true 76 194 285 270
Rectangle -7500403 true true 36 95 59 231
Rectangle -16777216 true false 90 210 270 240
Line -7500403 true 90 195 90 255
Line -7500403 true 120 195 120 255
Line -7500403 true 150 195 150 240
Line -7500403 true 180 195 180 255
Line -7500403 true 210 210 210 240
Line -7500403 true 240 210 240 240
Line -7500403 true 90 225 270 225
Circle -1 true false 37 73 32
Circle -1 true false 55 38 54
Circle -1 true false 96 21 42
Circle -1 true false 105 40 32
Circle -1 true false 129 19 42
Rectangle -7500403 true true 14 228 78 270

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
