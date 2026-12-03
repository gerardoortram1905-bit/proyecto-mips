# Simulación en ModelSim de tb_tipoI
# Uso: en la ventana Transcript de ModelSim escribe
#   cd C:/ruta/a/proyecto-mips
#   do sim/run_tipoI.do
# (las rutas de los archivos .mem son relativas a la carpeta del repositorio)

vlib work
vlog src/PC.v src/Sumador.v src/MemInstrucciones.v src/BancoRegistros.v src/alu.v \
     src/ALUControl.v src/UnidadControl.v src/Mux2a1.v src/Concatenador.v \
     src/sign_extend.v src/zero_extend.v src/ShiftLeft2.v src/MemDatos.v src/Datapath.v \
     tb/tb_tipoI.v
vsim -onfinish stop -voptargs=+acc work.tb_tipoI

add wave -divider "Reloj y PC"
add wave sim:/tb_tipoI/clk
add wave -radix unsigned     sim:/tb_tipoI/dut/pc
add wave -radix hexadecimal  sim:/tb_tipoI/dut/instr
add wave -radix unsigned     sim:/tb_tipoI/dut/pc_next
add wave -divider "Campos de la instruccion"
add wave -radix binary   sim:/tb_tipoI/dut/opcode
add wave -radix unsigned sim:/tb_tipoI/dut/rs
add wave -radix unsigned sim:/tb_tipoI/dut/rt
add wave -radix unsigned sim:/tb_tipoI/dut/rd
add wave -radix binary   sim:/tb_tipoI/dut/funct
add wave -radix decimal  sim:/tb_tipoI/dut/imm
add wave -divider "Senales de control"
add wave sim:/tb_tipoI/dut/RegDst
add wave sim:/tb_tipoI/dut/ALUSrc
add wave sim:/tb_tipoI/dut/MemtoReg
add wave sim:/tb_tipoI/dut/RegWrite
add wave sim:/tb_tipoI/dut/MemRead
add wave sim:/tb_tipoI/dut/MemWrite
add wave sim:/tb_tipoI/dut/Branch
add wave sim:/tb_tipoI/dut/Jump
add wave sim:/tb_tipoI/dut/ExtOp
add wave -radix binary sim:/tb_tipoI/dut/ALUOp
add wave -radix binary sim:/tb_tipoI/dut/alu_control
add wave -divider "Datos"
add wave -radix decimal  sim:/tb_tipoI/dut/read_data1
add wave -radix decimal  sim:/tb_tipoI/dut/read_data2
add wave -radix decimal  sim:/tb_tipoI/dut/imm_ext
add wave -radix decimal  sim:/tb_tipoI/dut/alu_b
add wave -radix decimal  sim:/tb_tipoI/dut/alu_result
add wave sim:/tb_tipoI/dut/zero
add wave -radix decimal  sim:/tb_tipoI/dut/mem_read_data
add wave -radix unsigned sim:/tb_tipoI/dut/write_reg
add wave -radix decimal  sim:/tb_tipoI/dut/write_data
add wave -divider "Siguiente PC"
add wave -radix unsigned sim:/tb_tipoI/dut/branch_target
add wave sim:/tb_tipoI/dut/PCSrc
add wave -radix unsigned sim:/tb_tipoI/dut/jump_address

run -all
wave zoom full
