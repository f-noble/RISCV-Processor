filename = top
pcf_file = ../iceBlinkPico.pcf

build:
	yosys -p "synth_ice40 -top top -json $(filename).json" $(filename).sv
	nextpnr-ice40 --up5k --package sg48 --json $(filename).json --pcf $(pcf_file) --asc $(filename).asc --freq 10
	icepack $(filename).asc $(filename).bin

prog: #for sram
	dfu-util --device 1d50:6146 --alt 0 -D $(filename).bin -R

clean:
	rm -rf $(filename).blif $(filename).asc $(filename).json $(filename).bin

test:
	iverilog -g2012 -o simulated_processor proj1_tb.sv
	vvp simulated_processor

lint:
	verilator --lint-only -Wall -Wno-PROCASSINIT $(file)
