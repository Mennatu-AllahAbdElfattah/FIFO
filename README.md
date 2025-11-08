# Synchronous FIFO – Verification Project

## Overview

This repository presents a **verification environment for a Synchronous FIFO** design.
The project includes SystemVerilog source code for the testbench, simulation scripts, coverage collection, and result documentation.
The focus is on functional verification, assertions, and testbench automation.

---

## Repository Structure

### **FIFO_code_files**

Verification resources:

* `FIFO_tb.sv` : Testbench for the FIFO
* `FIFO_transaction.sv` : Transaction class for driving and monitoring signals
* `FIFO_coverage.sv` : Functional coverage class
* `FIFO_scoreboard.sv` : Scoreboard class
* `FIFO_interface.sv` : Interface module for connecting DUT to testbench
* `shared_pkg.sv` : Shared package containing global variables and counters
* `run.do` : QuestaSim simulation script
* Other supporting SystemVerilog files

### **project_results**

Verification documentation and results:

* PDF report including simulation waveforms, coverage reports, and testbench analysis

---

## Tools & Environment

* **ModelSim / QuestaSim**: Simulation, waveform analysis, and coverage collection
* **SystemVerilog**: Testbench and verification code

---

## Author

**Mennatu-Allah Abd Elfattah**
Final-year Electronics & Communications Engineering student, Helwan University