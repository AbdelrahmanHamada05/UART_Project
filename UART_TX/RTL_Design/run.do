# QuestaSim / ModelSim script for the UART transmitter.
# Can be launched from any working directory:
#   do /path/to/UART_Project/UART_TX/RTL_Design/run.do

set script_dir [file dirname [file normalize [info script]]]
cd $script_dir

if {![file exists work]} {
    vlib work
}
vmap work [file join $script_dir work]

vlog -sv \
    UART_TX.v \
    FSM_block.v \
    party_calc.v \
    serializer.v \
    ../TestBench/UART_TX_tb.v

vsim -voptargs=+acc work.UART_TX_tb
do wave.do
run -all
