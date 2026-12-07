![CO2 emissions trading market](co2-banner.jpg)

# CO2 Emissions Trading Market: An Agent-Based Model

How do firm-level trading decisions and emission variation shape the stability of a carbon market?

## The question

How do individual firm-level trading behaviours and emission variations influence the overall stability and efficiency of a CO2 emissions trading market?

## The data

Simulated, not observed: firms trade emission permits inside an agent-based model, so the model generates its own data and no dataset is included. The report is qualitative by design. It compares runs by how long they keep going and how much trading happens, not by estimating prices or abatement.

## The model

Each firm is a turtle with a size, an emission cap, a current emission level, a surplus or deficit, the credits it holds and the money it can spend. A firm's cap is its size times the cap-multiplier, and its emissions start at its size times the base emission rate plus random noise. Firms sit in a grid, and a trade between two of them is drawn as a link. Three sliders set the number of factories, the cap-multiplier and the base emission rate, and the interface adds a plot of the average emission level plus monitors for total emissions, credit price and the spread of emission levels.

## One tick

A tick is one month. Emissions decay by 15%, then grow by a random amount drawn around a tenth of the firm's base rate. The model recomputes each firm's surplus or deficit, then up to five deficit firms per tick buy credits, each from the seller with the largest surplus, at the current credit price, as long as the buyer has the money. Price follows the market: 5 + (demand / supply) × 5. The run stops when every firm is inside its cap.

## Main finding

The cap-multiplier is what moves the market. With ten firms and the base emission rate at its maximum of 25, a cap-multiplier above 16 stopped the model quickly: most firms stayed inside their caps, almost no trading happened, and the system settled at once. At 16 or below, more firms ran over their cap, trading took off and the run went on much longer, so 16 behaves as a turning point. Holding the cap-multiplier at 16 with ten firms, base emission rates from 5 to 20 stopped the model very quickly, usually after the first tick, while higher rates kept it running, with no single turning point. The report reads all of this qualitatively, as shifts in trading and run length; it reports no prices or abatement totals. The full written report is in this repository as `co2-trading-report.pdf` (25 pages), and the project presentation as `co2-slides.pdf` (26 slides).

## Future extensions

The report lists five extensions it plans rather than features the model already has:

- Green technologies: firms invest in cleaner technology and cut their emissions over time.
- Dynamic government intervention: the cap or the credit price is changed directly, with penalties for firms that break the rules and incentives for those that comply.
- Market power differences: larger firms with more financial weight are added, to see whether they dominate the market.
- Tree absorption agents: environmental agents such as trees absorb emissions from nearby factories.
- Behavioral firms: some firms behave irrationally or conservatively, avoiding trades or reacting slowly to prices.

## Tools used

`NetLogo` 6.4.0, which runs the model. The one-page brief also lists Python; neither the model file nor the report contains Python code.

## How to run / reproduce

Open `CO2-Trading-Model.nlogo` in NetLogo, press Setup, then Go. Ten factories with the cap-multiplier at 16 and the base emission rate at 25 reproduces the turning point; raise the cap-multiplier above 16 to see the quick stop.

## Contents

- `README.md`: this file.
- `CO2-Trading-Model.nlogo`: the full NetLogo model, 882 lines, with its Interface and Info tabs.
- `co2-banner.jpg`: the banner above.
- `project-brief.pdf`: a one-page summary of the project.
- `co2-trading-report.pdf`: the full project report, 25 pages.
- `co2-slides.pdf`: the project presentation, 26 slides.

## Notes

- The model is an exploratory, qualitative simulation. No prices, abatement totals or fitted estimates are claimed, and none are reproduced here.
- Every figure quoted above comes from the full report, included in this repository as `co2-trading-report.pdf`.
- The report is included as submitted, with the email addresses and ID numbers from its cover table removed.

---

Hamsa Hani Elassal · [github.com/Hamsa-Elasaal](https://github.com/Hamsa-Elasaal)
