#!/bin/bash

RTL_FILES=(rtl/*.sv)
PASSED=0
FAILED=0

mkdir -p sim

for TB in tb/*_tb.sv; do
    NAME=$(basename "$TB" .sv)

    echo "======================================"
    echo "Running $NAME"
    echo "======================================"

    if iverilog -g2012 -s "$NAME" -o "sim/$NAME" "${RTL_FILES[@]}" "$TB"; then
        if vvp "sim/$NAME"; then
            PASSED=$((PASSED + 1))
        else
            echo "FAILED: $NAME"
            FAILED=$((FAILED + 1))
        fi
    else
        echo "COMPILE FAILED: $NAME"
        FAILED=$((FAILED + 1))
    fi
done

echo "======================================"
echo "REGRESSION SUMMARY"
echo "Testbenches passed: $PASSED"
echo "Testbenches failed: $FAILED"
echo "======================================"

if [ "$FAILED" -ne 0 ]; then
    exit 1
fi