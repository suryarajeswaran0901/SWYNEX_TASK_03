# Task 03: Simulate Testbench (VLSI Design Internship)

## Objective
Simulate testbench cases and compare expected outputs with observed outputs for the controller from Task 02.

## Function under test
y = ~reset & enable & input_a & input_b
(derived from the expected_output column of practice-data.csv)

## Assumptions
- Single clock, output registered on the rising edge
- Active-high synchronous reset and enable
- Valid inputs are 0 or 1 only; missing or other values are rejected

## Tools
Icarus Verilog, GTKWave, VS Code (Ubuntu)

## Workflow (original input to output)
1. data/practice-data.csv (original input, unchanged) is read by src/tb.v
2. Each row drives the design on a clock edge; the testbench compares y with expected_output
3. Results go to the console (results/sim-log.txt) and to results/output-results.csv
4. Three synthetic validation cases (V01 to V03) run after the CSV rows
5. A final line reports ALL TESTS PASSED or the number of failures

## Files
- data/practice-data.csv: original input (unchanged)
- data/data-dictionary.csv: field definitions
- src/logic.v: design under test (from Task 02)
- src/tb.v: testbench (deliverable)
- results/sim-log.txt: simulation log
- results/output-results.csv: expected vs observed output per row
- results/task_03_waveform.jpeg: waveform screenshot
- results/mutation-test-log.txt: run against a deliberately broken design
- results/validation-results.csv: validation cases
- docs/truth-table.md: truth table (from Task 01)

## How to reproduce
Run from the project folder:

    iverilog -o sim src/logic.v src/tb.v
    vvp sim | tee results/sim-log.txt
    gtkwave results/wave.vcd

Check that the testbench catches a bug (uses a temporary copy of the design, so src/logic.v is not changed):

    sed 's/enable & input_a & input_b/enable | input_a \& input_b/' src/logic.v > /tmp/bad.v
    iverilog -o /tmp/simbad /tmp/bad.v src/tb.v
    vvp /tmp/simbad | tee results/mutation-test-log.txt

Run the correct design again afterwards, because the broken-design run overwrites wave.vcd and output-results.csv.

## Results
- practice-data.csv: 16 rows compared, 0 failures
- V01 normal input: PASS
- V02 missing input (x): PASS
- V03 constraint violation: PASS
- V04 broken design: testbench reported 5 failures (4 of 16 practice rows plus V02), as expected (see results/mutation-test-log.txt)
- Final line of the correct run: RESULT: ALL TESTS PASSED

Test cases V01 to V03 are synthetic, defined inside tb.v.

![Waveform](results/task_03_waveform.jpeg)

In the waveform, y goes high at T8 and at V01. The red x values at the end are the missing-input test V02.

## Changes made
Reused the Task 02 design. Upgraded the testbench to a self-checking one that writes an output CSV and prints a final verdict. Original data unchanged. No values were silently replaced.

## Limitations
- Simulation only; no synthesis or timing analysis in this task
- V03 is checked by the testbench, since a 1-bit signal cannot hold the value 2
- Clock and reset style are my own assumptions; the data has no clock column
- y is unknown (x) until the first clock edge, since there is no power-up value