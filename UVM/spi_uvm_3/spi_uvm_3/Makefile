TC ?= spi_test
SEED ?= $(shell date +%m%d%H%M%S) # 실행할 때마다 시드가 바뀌도록 현재 시간 기반으로 설정 가능

VCS_OPTS := -full64 -sverilog 
VCS_OPTS += -ntb_opts uvm-1.2 
VCS_OPTS += -timescale=1ns/1ps 
VCS_OPTS += -debug_access+all -kdb -lca
VCS_OPTS += +incdir+./rtl +incdir+./tb # RTL과 TB 폴더 인클루드 경로 명시
VCS_OPTS += -cm line+cond+fsm+tgl+branch+assert

SIM_OPTS += +UVM_VERBOSITY=UVM_MEDIUM
SIM_OPTS += +ntb_random_seed=$(SEED)
SIM_OPTS += +UVM_TESTNAME=$(TC)
SIM_OPTS += -cm line+cond+fsm+tgl+branch+assert
SIM_OPTS += -cm_dir coverage.vdb
SIM_OPTS += -cm_name $(TC)_$(SEED) # 테스트별로 커버리지 이름 구분
SIM_OPTS += -l sim_$(TC).log        # 테스트별 로그 파일 생성

VERDI_OPTS := -covdir coverage.vdb -dbdir simv.daidir -ssf novas.fsdb

.PHONY: compile sim verdi vw vc clean urg

compile:
	vcs $(VCS_OPTS) -f filelist.f -o simv

sim: compile
	./simv $(SIM_OPTS)

verdi: 
	verdi $(VERDI_OPTS) &

vw:
	verdi -dbdir simv.daidir -ssf novas.fsdb &

vc:
	verdi -cov codir coverage.vdb & 

clean:
	rm -rf simv* csrc *.key *.h *.log *.fsdb.* novas* *.conf *LOG coverage.vdb urgReport