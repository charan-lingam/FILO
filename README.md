# Synchronous FILO (First-In, Last-Out / Stack) Verilog Design

This repository contains a clean, synthesizable implementation of a **Synchronous FILO (First-In, Last-Out / Stack) buffer** in Verilog, accompanied by a comprehensive testbench for functional verification.

---

## Design Specifications

* **Data Width:** 8-bit (`[7:0]`)
* **FILO Depth:** 16 locations (`mem [15:0]`)
* **Clocking:** Synchronous single-clock domain (`clk`)
* **Reset:** Synchronous reset (`rst`)
* **Status Flags:** 
  * `full`: Asserts high when stack count reaches maximum capacity (16 elements).
  * `empty`: Asserts high when stack count is zero.

---

## Module Ports & Interface

### FILO Block Diagram

```mermaid
graph LR
    in["in [7:0] (Input Data)"] --> DUT[FILO Stack Module]
    clk["clk (Clock)"] --> DUT
    rst["rst (Reset)"] --> DUT
    wr_en["wr_en (Push Enable)"] --> DUT
    rd_en["rd_en (Pop Enable)"] --> DUT
    DUT --> out["out [7:0] (Output Data)"]
    DUT --> count["count [4:0] (Stack Count)"]
    DUT --> full["full (Status Flag)"]
    DUT --> empty["empty (Status Flag)"]
    style DUT fill:#4a90e2,stroke:#333,stroke-width:2px,color:#fff
```

### Port List

| Port Name | Direction | Width | Type | Description |
|-----------|-----------|-------|------|-------------|
| `in`      | Input     | 8     | wire | Data input bus |
| `clk`     | Input     | 1     | wire | System clock |
| `rst`     | Input     | 1     | wire | Synchronous Reset |
| `wr_en`   | Input     | 1     | wire | Write / Push Enable (pushes data onto stack if not full) |
| `rd_en`   | Input     | 1     | wire | Read / Pop Enable (pops data from top of stack if not empty) |
| `out`     | Output    | 8     | reg  | Registered data output bus |
| `count`   | Output    | 5     | reg  | Current stack occupancy counter (0 to 16) |
| `full`    | Output    | 1     | wire | Active-high flag indicating FILO stack is full (`count == 16`) |
| `empty`   | Output    | 1     | wire | Active-high flag indicating FILO stack is empty (`count == 0`) |

---

## Architecture and RTL Logic

The FILO stack memory buffer `reg [7:0] mem [15:0]` is indexed dynamically using the occupancy counter `count`:

1. **Push Operation (Write Only):** When `wr_en` is active and the stack is not `full`, input data is stored at `mem[count]` and `count` is incremented.
2. **Pop Operation (Read Only):** When `rd_en` is active and the stack is not `empty`, output data is retrieved from top of stack `mem[count - 1]` and `count` is decremented.
3. **Simultaneous Push & Pop:** When both `wr_en` and `rd_en` are active on a non-empty stack, top element `mem[count - 1]` is retrieved while being replaced with incoming data `in`. The element count remains unchanged.
4. **Boundary Protection:** Safeguards against write overflow (when full) and read underflow (when empty).

---

## Verification & Testbench (`FILO_tb.v`)

A self-checking Verilog testbench tests all edge cases and verifies robust operation:

* **Test 1 (Initial Reset State):** Asserts reset state (`empty = 1`, `full = 0`, `count = 0`).
* **Test 2 (Push Operation):** Pushes 5 elements onto the stack.
* **Test 3 (Pop & LIFO Order Check):** Pops 5 elements and verifies Last-In, First-Out sequence ordering.
* **Test 4 (Full Capacity Check):** Fills stack to maximum capacity (16 items) and checks `full` flag.
* **Test 5 (Overflow Protection):** Attempts to push data to a full stack and confirms overflow prevention.
* **Test 6 (Pop from Full State):** Pops an element from full state and checks count transitions to 15.
* **Test 7 (Simultaneous Push & Pop):** Validates concurrent top-element read and replace operation.

---

## How to Run & Synthesize

### Icarus Verilog Simulation
To compile and simulate using Icarus Verilog (`iverilog`):
```bash
iverilog -o FILO_sim FILO.v FILO_tb.v
vvp FILO_sim
```

### Intel Quartus Prime Synthesis
1. Open Intel Quartus Prime.
2. Select **File** -> **Open Project...** and choose **`FILO.qpf`**.
3. Run **Start Compilation** for logic synthesis and fitting.
