vlib work
vlog -f src_file.list +define+SIM +cover -covercells
vsim -voptargs=+acc work.TOP_MODULE -cover
run 0
add wave /TOP_MODULE/intf_inst/*
add wave -position insertpoint sim:/TOP_MODULE/MON/trans
add wave -position insertpoint sim:/TOP_MODULE/MON/sb
add wave -position insertpoint sim:/TOP_MODULE/MON/cov
coverage save FIFO_TB.ucdb -onexit
run -all
