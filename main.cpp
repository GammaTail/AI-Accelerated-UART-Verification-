#include "Vtb_top.h"
#include "verilated.h"
#include "verilated_fst_c.h"
#include "verilated_vcd_c.h"
using namespace std;

int main(int argc, char** argv) {
    cout << "--- Starting Simulation ---" << endl; 
    VerilatedContext* contextp = new VerilatedContext;
    contextp->commandArgs(argc, argv);
    Vtb_top* top = new Vtb_top{contextp, "TOP"};

    Verilated::traceEverOn(true);
    VerilatedVcdC* tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("waveform.vcd");

    // Simulation Loop: Just keep calling eval() until SV calls $finish
    while (!contextp->gotFinish()) {
        top->eval();
        tfp->dump(contextp->time());
        contextp->timeInc(1);
    }

    tfp->close();
    top->final();
    delete top;
    delete contextp;
    delete tfp;
    return 0;
}