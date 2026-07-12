TOPLEVEL_LANG = verilog
VERILOG_SOURCES = $(PWD)/uart.v

TOPLEVEL = uart_top
MODULE = uart_test

SIM = icarus
WAVES = 1

#include $(shell cocotb-config --makefiles)/Makefile.inc
include $(shell cocotb-config --makefiles)/Makefile.sim

clean::
	rm -rf sim_build *.vcd *.fst *.xml *.lxt *.log uart_coverage.yml
