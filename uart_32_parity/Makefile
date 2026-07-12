# UART Coverage Test Makefile
TOPLEVEL_LANG = verilog
VERILOG_SOURCES = $(PWD)/uart.v

TOPLEVEL = uart_top
MODULE = uart_test

SIM = icarus
WAVES = 1

# Simulation arguments for better debugging
SIM_ARGS += -lxt2
COMPILE_ARGS += -g2012

# Enable waveform dumping
ifeq ($(WAVES), 1)
    COMPILE_ARGS += -DCOCOTB_WAVES=1
endif

# Include the cocotb sim makefile
include $(shell cocotb-config --makefiles)/Makefile.sim

# Additional targets
.PHONY: clean view waves coverage

# Clean all generated files
clean::
	rm -rf sim_build *.vcd *.fst *.xml *.lxt *.log uart_coverage.yml __pycache__

# View waveforms (requires GTKWave)
view:
	@if [ -f sim_build/uart_top.fst ]; then \
		gtkwave sim_build/uart_top.fst; \
	else \
		echo "No waveform file found. Run 'make' first."; \
	fi

# Alias for viewing waveforms
waves: view

# View coverage report
coverage:
	@if [ -f uart_coverage.yml ]; then \
		echo "Coverage report:"; \
		cat uart_coverage.yml; \
	else \
		echo "No coverage file found. Run 'make' first."; \
	fi

# Help target
help:
	@echo "Available targets:"
	@echo "  make           - Run the simulation"
	@echo "  make clean     - Clean all generated files"
	@echo "  make view      - View waveforms with GTKWave"
	@echo "  make waves     - Alias for 'make view'"
	@echo "  make coverage  - Display coverage report"
	@echo "  make help      - Show this help"

# Set default goal
.DEFAULT_GOAL := sim
