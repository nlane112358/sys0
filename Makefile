.PHONY: test clean

test:
	verilator -cc --exe --build \
		--top-module half_adder \
		hardware/logic/half_adder.sv \
		tests/half_adder_test.cpp
	./obj_dir/Vhalf_adder

clean:
	rm -rf obj_dir
