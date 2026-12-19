SBY ?= sby

.PHONY: bmc prove cover bug-demo check-all clean

bmc:
	$(SBY) -f formal/rv32_core.sby bmc

prove:
	$(SBY) -f formal/rv32_core.sby prove

cover:
	$(SBY) -f formal/rv32_core.sby cover

bug-demo:
	$(SBY) -f formal/rv32_core.sby bmc_bug

check-all: bmc prove cover

clean:
	rm -rf formal/rv32_core_*
