#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock

TIME_UNIT = "ns"
CLOCK_PERIOD = 10


@cocotb.test()
async def main_test(dut):
    """Try accessing the design."""

    dut._log.info("Running test...")

    # Assert reset
    dut.reset.value = 1

    # Start clock
    dut._log.info("Starting clock with period %d %s..." % (CLOCK_PERIOD, TIME_UNIT))
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD, unit=TIME_UNIT).start())

    # Hold reset for two cycles, then de-assert it
    await Timer(2 * CLOCK_PERIOD, unit=TIME_UNIT)
    dut.reset.value = 0

    for i in range(8):
        await RisingEdge(dut.clk)
        dut.addr.value = ((2 * i) << 12) | (i << 6)
        dut.data_in.value = i
        dut.write_enable.value = 1

    await Timer(4 * CLOCK_PERIOD, unit=TIME_UNIT)

    for i in range(8):
        await RisingEdge(dut.clk)
        dut.addr.value = ((2 * i) << 12) | (i << 6)
        dut.data_in.value = 0
        dut.write_enable.value = 0

    await Timer(8 * CLOCK_PERIOD, unit=TIME_UNIT)
    dut._log.info("Test done")
