verdiSetActWin -dock widgetDock_<Watch>
simSetSimulator "-vcssv" -exec "simv" -args
debImport "-covdir" "coverage.vdb" "-dbdir" "simv.daidir"
wvCreateWindow
wvOpenFile -win $_nWave2 {/home/hedu11/eojin/spi_uvm/novas.fsdb}
verdiSetActWin -win $_nWave2
verdiWindowResize -win $_Verdi_1 "8" "31" "2560" "1369"
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcTBInvokeSim
verdiSetActWin -win $_InteractiveConsole_3
verdiDockWidgetSetCurTab -dock windowDock_nWave_2
verdiSetActWin -win $_nWave2
srcHBDrag -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
wvDumpScope "tb_spi.s_if"
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 0)}
wvRenameGroup -win $_nWave2 {G1} {s_if(spi_if)}
wvAddSignal -win $_nWave2 "/tb_spi/s_if/clk" "/tb_spi/s_if/reset" \
           "/tb_spi/s_if/cpol" "/tb_spi/s_if/cpha" \
           "/tb_spi/s_if/clk_div\[7:0\]" "/tb_spi/s_if/start" \
           "/tb_spi/s_if/m_tx_data\[7:0\]" "/tb_spi/s_if/m_rx_data\[7:0\]" \
           "/tb_spi/s_if/m_done" "/tb_spi/s_if/m_busy" "/tb_spi/s_if/sclk" \
           "/tb_spi/s_if/cs_n" "/tb_spi/s_if/mosi" "/tb_spi/s_if/miso" \
           "/tb_spi/s_if/s_tx_data\[7:0\]" "/tb_spi/s_if/s_rx_data\[7:0\]" \
           "/tb_spi/s_if/s_done" "/tb_spi/s_if/s_busy"
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 0)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 18)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 18)}
wvSetPosition -win $_nWave2 {("G2" 0)}
srcTBRunSim
wvSelectGroup -win $_nWave2 {G2}
verdiSetActWin -win $_nWave2
wvZoomAll -win $_nWave2
wvSelectGroup -win $_nWave2 {G2}
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
srcHBDrag -win $_nTrace1
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 5)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 7)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 9)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 11)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 12)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 13)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 14)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 15)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 16)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 17)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 18)}
wvSetPosition -win $_nWave2 {("G2" 0)}
wvDumpScope "tb_spi.u_spi_slave"
wvSetPosition -win $_nWave2 {("u_spi_slave" 0)}
wvRenameGroup -win $_nWave2 {G2} {u_spi_slave}
wvAddSignal -win $_nWave2 "/tb_spi/u_spi_slave/clk" "/tb_spi/u_spi_slave/reset" \
           "/tb_spi/u_spi_slave/cs_n" "/tb_spi/u_spi_slave/sclk" \
           "/tb_spi/u_spi_slave/mosi" "/tb_spi/u_spi_slave/miso" \
           "/tb_spi/u_spi_slave/rx_data\[7:0\]" \
           "/tb_spi/u_spi_slave/tx_data\[7:0\]" "/tb_spi/u_spi_slave/spi_done" \
           "/tb_spi/u_spi_slave/spi_busy"
wvSetPosition -win $_nWave2 {("u_spi_slave" 0)}
wvSetPosition -win $_nWave2 {("u_spi_slave" 10)}
wvSetPosition -win $_nWave2 {("u_spi_slave" 10)}
wvScrollDown -win $_nWave2 2
wvSelectGroup -win $_nWave2 {G3}
verdiSetActWin -win $_nWave2
wvSelectSignal -win $_nWave2 {( "u_spi_slave" 1 )} 
wvSelectSignal -win $_nWave2 {( "u_spi_slave" 1 2 3 4 5 6 7 8 9 10 )} 
wvCut -win $_nWave2
wvSetPosition -win $_nWave2 {("u_spi_slave" 0)}
wvSelectGroup -win $_nWave2 {u_spi_slave}
wvCut -win $_nWave2
wvSetPosition -win $_nWave2 {("G3" 0)}
wvSetPosition -win $_nWave2 {("s_if(spi_if)" 18)}
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "tb_spi.u_spi_master" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_cs_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_edge_slck" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_edge_slck" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_edge_slck" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_mosi_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_mosi_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_mosi_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_mosi_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_sclk_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_sclk_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_sclk_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_mosi_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_mosi_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_mosi_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_sclk_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_sclk_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_sclk_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave.u_cs_sync" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave.u_cs_sync" -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
srcSetScope "tb_spi.u_spi_slave" -delim "." -win $_nTrace1
srcHBSelect "tb_spi.u_spi_slave" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Member>
verdiDockWidgetSetCurTab -dock widgetDock_<Local>
verdiSetActWin -dock widgetDock_<Local>
srcTBStackBrowser -select "tb_spi@0.tb_spi@29.run_test@29" -active
verdiSetActWin -dock widgetDock_<Stack>
srcTBStackBrowser -select "tb_spi@0.tb_spi@29" -active
srcTBStackBrowser -select "tb_spi@0" -active
srcTBStackBrowser -select "tb_spi@0.tb_spi@29.run_test@29" -active
srcTBStackBrowser -select "tb_spi@0.tb_spi@29.run_test@29.uvm_root::run_test@29" \
           -active
srcTBStackBrowser -select "tb_spi@0.tb_spi@29.run_test@29" -active
srcTBStackBrowser -select "tb_spi@0.tb_spi@29" -active
srcTBStackBrowser -select "tb_spi@0" -active
srcTBStackBrowser -select "tb_spi@0.tb_spi@29.run_test@29.uvm_root::run_test@29" \
           -active
verdiDockWidgetSetCurTab -dock widgetDock_<Member>
verdiSetActWin -dock widgetDock_<Member>
verdiDockWidgetSetCurTab -dock widgetDock_<Local>
verdiSetActWin -dock widgetDock_<Local>
verdiDockWidgetSetCurTab -dock widgetDock_<Class._Tree>
verdiSetActWin -dock widgetDock_<Class._Tree>
verdiDockWidgetSetCurTab -dock widgetDock_<Object._Tree>
verdiSetActWin -dock widgetDock_<Object._Tree>
srcTBObjectBrowser -treeSel -select "uvm_custom_install_verdi_recording"
srcTBObjectBrowser -treeSel -select "uvm_custom_install_recording"
verdiDockWidgetSetCurTab -dock widgetDock_<Decl._Tree>
verdiSetActWin -dock widgetDock_<Decl._Tree>
verdiDockWidgetSetCurTab -dock widgetDock_<Stack>
verdiSetActWin -dock widgetDock_<Stack>
verdiDockWidgetSetCurTab -dock widgetDock_<Inst._Tree>
verdiSetActWin -dock widgetDock_<Inst._Tree>
verdiDockWidgetSetCurTab -dock widgetDock_<Decl._Tree>
verdiSetActWin -dock widgetDock_<Decl._Tree>
srcTBTreeAction -win $_nTrace1 -path "spi_slave"
verdiDockWidgetSetCurTab -dock widgetDock_<Inst._Tree>
verdiSetActWin -dock widgetDock_<Inst._Tree>
debExit
