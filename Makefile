VERILATOR = verilator

LOGIC = hardware/logic
CPU = hardware/cpu

ADDER_SRC = \
	$(LOGIC)/half_adder.sv \
	$(LOGIC)/full_adder.sv \
	$(LOGIC)/adder.sv

CPU_SRC = \
	$(ADDER_SRC) \
	$(LOGIC)/mux.sv \
	$(CPU)/alu.sv \
	$(CPU)/register_file.sv \
	$(CPU)/decoder.sv \
	$(CPU)/immediate.sv \
	$(CPU)/branch.sv \
	$(CPU)/load_store.sv \
	$(CPU)/program_counter.sv \
	$(CPU)/cpu.sv

SOC_SRC = \
	$(CPU_SRC) \
	hardware/memory/rom.sv \
	hardware/memory/ram.sv \
	hardware/soc/soc.sv

.PHONY: all test test-half-adder test-alu \
        test-counter test-cpu test-soc clean

all: test

test: test-half-adder test-alu test-counter test-cpu test-soc

test-half-adder:
	mkdir -p build/half_adder
	$(VERILATOR) --cc --exe --build \
		--Mdir build/half_adder \
		--top-module half_adder \
		$(LOGIC)/half_adder.sv \
		$(CURDIR)/tests/half_adder_test.cpp
	./build/half_adder/Vhalf_adder

test-alu:
	mkdir -p build/alu
	$(VERILATOR) --cc --exe --build \
		--Mdir build/alu \
		--top-module alu \
		$(ADDER_SRC) \
		$(CPU)/alu.sv \
		$(CURDIR)/tests/alu_test.cpp
	./build/alu/Valu

test-counter:
	mkdir -p build/counter
	$(VERILATOR) --cc --exe --build \
		--Mdir build/counter \
		--top-module counter \
		$(ADDER_SRC) \
		$(LOGIC)/register.sv \
		$(LOGIC)/counter.sv \
		$(CURDIR)/tests/counter_test.cpp
	./build/counter/Vcounter

test-cpu:
	mkdir -p build/cpu
	$(VERILATOR) --cc --exe --build \
		--Mdir build/cpu \
		--top-module cpu \
		$(CPU_SRC) \
		$(CURDIR)/tests/cpu_test.cpp
	./build/cpu/Vcpu

test-soc:
	mkdir -p build/soc
	$(VERILATOR) --cc --exe --build \
		--Mdir build/soc \
		--top-module soc \
		$(SOC_SRC) \
		$(CURDIR)/tests/soc_test.cpp
	./build/soc/Vsoc

clean:
	rm -rf build obj_dir

