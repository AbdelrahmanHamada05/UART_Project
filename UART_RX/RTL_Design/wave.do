onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -color Magenta /UART_RX_tb/CLK
add wave -noupdate -color {Sky Blue} /UART_RX_tb/RST
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/TX_CLK_PERIOD
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/RX_CLK_PERIOD
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/RX_IN
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/prescale
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/PAR_EN
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/PAR_TYP
add wave -noupdate -expand -group {TOP MODULE} /UART_RX_tb/data_valid
add wave -noupdate -expand -group {TOP MODULE} -color Wheat /UART_RX_tb/P_DATA
add wave -noupdate -expand -group {TOP MODULE} -color Aquamarine /UART_RX_tb/Parity_Error
add wave -noupdate -expand -group {TOP MODULE} -color Aquamarine /UART_RX_tb/Stop_Error
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/current_state
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/next_state
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/edge_bit_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/bit_cnt
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/edge_cnt
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/dat_samp_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/deser_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/par_check_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/PAR_EN
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/par_err
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/stp_check_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/stp_err
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/strt_check_en
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/strt_glitch
add wave -noupdate -group FSM /UART_RX_tb/DUT/fsm/RX_IN
add wave -noupdate -expand -group {DATA SAMPLING} /UART_RX_tb/DUT/data_sampler/edge_cnt
add wave -noupdate -expand -group {DATA SAMPLING} /UART_RX_tb/DUT/data_sampler/prescale
add wave -noupdate -expand -group {DATA SAMPLING} /UART_RX_tb/DUT/data_sampler/ones
add wave -noupdate -expand -group {DATA SAMPLING} /UART_RX_tb/DUT/data_sampler/zeros
add wave -noupdate -expand -group {DATA SAMPLING} /UART_RX_tb/DUT/data_sampler/sampled_bit
add wave -noupdate -expand -group DESERIALIZER /UART_RX_tb/DUT/deser/deser_en
add wave -noupdate -expand -group DESERIALIZER /UART_RX_tb/DUT/deser/sampled_bit
add wave -noupdate -expand -group DESERIALIZER /UART_RX_tb/DUT/deser/P_DATA
add wave -noupdate -expand -group DESERIALIZER /UART_RX_tb/DUT/deser/count
add wave -noupdate -group {START CHECK} /UART_RX_tb/DUT/start_chk/strt_check_en
add wave -noupdate -group {START CHECK} /UART_RX_tb/DUT/start_chk/RX_IN
add wave -noupdate -group {START CHECK} /UART_RX_tb/DUT/start_chk/edge_cnt
add wave -noupdate -group {START CHECK} /UART_RX_tb/DUT/start_chk/strt_glitch
add wave -noupdate -group {START CHECK} /UART_RX_tb/DUT/start_chk/strt_glitch
add wave -noupdate -group {PARITY CHECK} /UART_RX_tb/DUT/par_chk/par_check_en
add wave -noupdate -group {PARITY CHECK} /UART_RX_tb/DUT/par_chk/sampled_bit
add wave -noupdate -group {PARITY CHECK} /UART_RX_tb/DUT/par_chk/PAR_TYP
add wave -noupdate -group {PARITY CHECK} /UART_RX_tb/DUT/par_chk/P_DATA
add wave -noupdate -group {PARITY CHECK} /UART_RX_tb/DUT/par_chk/par_err
add wave -noupdate -group {STOP CHECK} /UART_RX_tb/DUT/stop_chk/stp_check_en
add wave -noupdate -group {STOP CHECK} /UART_RX_tb/DUT/stop_chk/RX_IN
add wave -noupdate -group {STOP CHECK} /UART_RX_tb/DUT/stop_chk/edge_cnt
add wave -noupdate -group {STOP CHECK} /UART_RX_tb/DUT/stop_chk/prescale
add wave -noupdate -group {STOP CHECK} /UART_RX_tb/DUT/stop_chk/stp_err
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {57999889 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {120678760 ps}
