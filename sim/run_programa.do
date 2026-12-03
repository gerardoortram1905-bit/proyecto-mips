# Simulación en ModelSim de tb_programa
# Uso: en la ventana Transcript de ModelSim escribe
#   cd C:/ruta/a/proyecto-mips
#   do sim/run_programa.do
# (las rutas de los archivos .mem son relativas a la carpeta del repositorio)

vlib work
vlog src/PC.v src/Sumador.v src/MemInstrucciones.v src/BancoRegistros.v src/alu.v \
     src/ALUControl.v src/UnidadControl.v src/Mux2a1.v src/Concatenador.v \
     src/sign_extend.v src/zero_extend.v src/ShiftLeft2.v src/MemDatos.v src/Datapath.v \
     tb/tb_programa.v
vsim -onfinish stop -voptargs=+acc work.tb_programa

add wave -divider "Reloj y PC"
add wave sim:/tb_programa/clk
add wave -radix unsigned     sim:/tb_programa/dut/pc
add wave -radix hexadecimal  sim:/tb_programa/dut/instr
add wave -radix unsigned     sim:/tb_programa/dut/pc_next
add wave -divider "Campos de la instruccion"
add wave -radix binary   sim:/tb_programa/dut/opcode
add wave -radix unsigned sim:/tb_programa/dut/rs
add wave -radix unsigned sim:/tb_programa/dut/rt
add wave -radix unsigned sim:/tb_programa/dut/rd
add wave -radix binary   sim:/tb_programa/dut/funct
add wave -radix decimal  sim:/tb_programa/dut/imm
add wave -divider "Senales de control"
add wave sim:/tb_programa/dut/RegDst
add wave sim:/tb_programa/dut/ALUSrc
add wave sim:/tb_programa/dut/MemtoReg
add wave sim:/tb_programa/dut/RegWrite
add wave sim:/tb_programa/dut/MemRead
add wave sim:/tb_programa/dut/MemWrite
add wave sim:/tb_programa/dut/Branch
add wave sim:/tb_programa/dut/Jump
add wave sim:/tb_programa/dut/ExtOp
add wave -radix binary sim:/tb_programa/dut/ALUOp
add wave -radix binary sim:/tb_programa/dut/alu_control
add wave -divider "Datos"
add wave -radix decimal  sim:/tb_programa/dut/read_data1
add wave -radix decimal  sim:/tb_programa/dut/read_data2
add wave -radix decimal  sim:/tb_programa/dut/imm_ext
add wave -radix decimal  sim:/tb_programa/dut/alu_b
add wave -radix decimal  sim:/tb_programa/dut/alu_result
add wave sim:/tb_programa/dut/zero
add wave -radix decimal  sim:/tb_programa/dut/mem_read_data
add wave -radix unsigned sim:/tb_programa/dut/write_reg
add wave -radix decimal  sim:/tb_programa/dut/write_data
add wave -divider "Siguiente PC"
add wave -radix unsigned sim:/tb_programa/dut/branch_target
add wave sim:/tb_programa/dut/PCSrc
add wave -radix unsigned sim:/tb_programa/dut/jump_address

run -all
wave zoom full
