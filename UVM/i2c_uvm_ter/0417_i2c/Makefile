# vcs -full64 -sverilog -debug_access+all -kdb -lca -ntb_opts uvm-1.2 -timescale=1ns/1ps -o simv ./rtl/real_i2c_top.sv ./tb/tb_i2c.sv
TC ?= i2c_basic_test
SEED ?= 1234

VCS_OPTS  = -full64 -sverilog 
VCS_OPTS += -ntb_opts uvm-1.2  
VCS_OPTS += -timescale=1ns/1ps 
VCS_OPTS += -debug_access+all -kdb -lca
VCS_OPTS +=	+incdir+./tb
VCS_OPTS += -cm line+cond+fsm+tgl+branch+assert


#SIM_OPTS += +UVM_VERBOSITY=UVM_HIGH
SIM_OPTS += +ntb_random_seeds=$(SEED)
#SIM_OPTS += +UVM_TESTNAME=$(TC)
SIM_OPTS += -cm line+cond+fsm+tgl+branch+assert
SIM_OPTS += -cm_dir coverage.vdb
SIM_OPTS += -cm_name sim1

VERDI_OPTS = -coverdir coverager.vdb -dbdir simv.daidir -ssf i2c_sim.fsdb 


.PHONY: compile sim clean 

compile:
	vcs $(VCS_OPTS) -f filelist.f -o simv 
	@echo "타겟 [$@] 완료"

sim: compile
	./simv $(SIM_OPTS) +UVM_TESTNAME=i2c_directed_test
	@echo "의존 타겟 [$<] 완료"
	@echo "타겟 [$@] 완료"
	
verdi: sim
	verdi $(VERDI_OPTS) -ssf i2c_sim.fsdb &
vw:
	verdi -dbdir simv.daidir -ssf i2c_sim.fsdb &

vc:
	verdi -cov -covdir coverage.vdb &

clean:
	rm -rf simv* csrc *.key *.h *.log *.fsdb novas* *.conf *Log *vdb
	@echo "결과물 정리중.."