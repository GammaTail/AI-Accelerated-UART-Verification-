#!/bin/bash
set -x

export ONNXRUNTIME_DIR=/home/shalin/uart/onnxruntime-linux-x64-1.16.1
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:$ONNXRUNTIME_DIR/lib

rm -rf obj_dir

verilator --cc --trace --coverage -Wno-fatal --timing -sv \
  +incdir+verif_cvae_rx/env/ \
  +incdir+verif_cvae_rx/intf/ \
  +incdir+verif_cvae_rx/test/ \
  src/uart_rx.sv \
  verif_cvae_rx/intf/uart_if.sv \
  verif_cvae_rx/env/uart_pkg.sv \
  verif_cvae_rx/test/uart_test.sv \
  verif_cvae_rx/top/tb_top.sv \
  --exe "$(pwd)/main.cpp" "$(pwd)/cvae_dpi.cpp" \
  -CFLAGS "-I$ONNXRUNTIME_DIR/include" \
  -LDFLAGS "-L$ONNXRUNTIME_DIR/lib -lonnxruntime" \
  --top-module tb_top

cd obj_dir
# Copy the model into the build folder so the program can find it
cp ../cvae_decoder.onnx .
make -f Vtb_top.mk

if [ -f "Vtb_top" ]; then
    ./Vtb_top
else
    echo "Compilation failed!"
fi