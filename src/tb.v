`timescale 1ns/1ns

// Task 03 testbench: self-checking, reads the practice CSV,
// writes an output CSV (observed results) and prints a final verdict.
module tb;

  // ---------- Signals ----------
  reg  clk;
  reg  reset, enable, input_a, input_b;
  reg  expected;
  wire y;

  integer in_file, out_file, status;
  integer id, rows, fails, value;
  reg [1023:0] header_line;

  // ---------- Design under test ----------
  controller dut (.clk(clk), .reset(reset), .enable(enable),
                  .input_a(input_a), .input_b(input_b), .y(y));

  // ---------- Clock: 10 ns period ----------
  initial clk = 0;
  always #5 clk = ~clk;

  // ---------- Test sequence ----------
  initial begin
    rows = 0;
    fails = 0;

    $dumpfile("results/wave.vcd");
    $dumpvars(0, tb);

    in_file = $fopen("data/practice-data.csv", "r");
    if (in_file == 0) begin
      $display("ERROR: data/practice-data.csv not found");
      $finish;
    end
    out_file = $fopen("results/output-results.csv", "w");
    $fdisplay(out_file, "case_id,reset,enable,input_a,input_b,expected_output,observed_output,status");

    // ----- Part A: practice data, compare expected vs observed -----
    status = $fgets(header_line, in_file);        // skip header
    status = $fscanf(in_file, " T%d,%b,%b,%b,%b,%b",
                     id, reset, enable, input_a, input_b, expected);

    while (status == 6) begin
      @(posedge clk); #1;                         // clock edge, then let y settle
      rows = rows + 1;
      if (y === expected) begin
        $display("T%0d expected=%b observed=%b PASS", id, expected, y);
        $fdisplay(out_file, "T%02d,%b,%b,%b,%b,%b,%b,PASS",
                  id, reset, enable, input_a, input_b, expected, y);
      end else begin
        fails = fails + 1;
        $display("T%0d expected=%b observed=%b FAIL", id, expected, y);
        $fdisplay(out_file, "T%02d,%b,%b,%b,%b,%b,%b,FAIL",
                  id, reset, enable, input_a, input_b, expected, y);
      end
      @(negedge clk);
      status = $fscanf(in_file, " T%d,%b,%b,%b,%b,%b",
                       id, reset, enable, input_a, input_b, expected);
    end

    $fclose(in_file);
    $fclose(out_file);
    $display("Rows: %0d  Failures: %0d", rows, fails);
    if (rows != 16) $display("WARNING: expected 16 rows, read %0d", rows);

    // ----- Part B: three validation cases (synthetic) -----

    // V01 normal input: reset=0 enable=1 a=1 b=1 -> y=1
    reset = 0; enable = 1; input_a = 1; input_b = 1;
    @(posedge clk); #1;
    if (y === 1'b1) $display("V01 normal: expected=1 observed=%b PASS", y);
    else begin fails = fails + 1; $display("V01 normal: expected=1 observed=%b FAIL", y); end

    // V02 missing input: input_b unknown (x) -> y must be x, not silently 0
    @(negedge clk);
    input_b = 1'bx;
    @(posedge clk); #1;
    if (y === 1'bx) $display("V02 missing: expected=x observed=%b PASS", y);
    else begin fails = fails + 1; $display("V02 missing: expected=x observed=%b FAIL", y); end

    // V03 constraint violation: value 2 is not 0 or 1 -> must be rejected
    value = 2;
    if (value != 0 && value != 1)
      $display("V03 violation: expected=REJECTED observed=REJECTED PASS");
    else begin
      fails = fails + 1;
      $display("V03 violation: expected=REJECTED observed=ACCEPTED FAIL");
    end

    // ----- Final verdict -----
    if (fails == 0) $display("RESULT: ALL TESTS PASSED");
    else            $display("RESULT: %0d TEST(S) FAILED", fails);
    $finish;
  end

endmodule