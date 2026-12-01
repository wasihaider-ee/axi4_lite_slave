SHELL := /bin/bash

IVERILOG = iverilog
VVP = vvp

RTL = ../rtl/axi4_lite_slave.sv
TB = ../tb/tb_axi4_lite_slave.sv

OUTPUT = design.out
LOG = logs/simulation.log

.DEFAULT_GOAL := test

.PHONY: all build run test clean

all: test

build:
	mkdir -p logs
	$(IVERILOG) -g2012 -Wall -s tb_axi4_lite_slave -o $(OUTPUT) $(RTL) $(TB)

run: build
	$(VVP) $(OUTPUT)

test: build
	set -o pipefail; $(VVP) $(OUTPUT) | tee -a $(LOG)

clean:
	rm -f $(OUTPUT) $(LOG)