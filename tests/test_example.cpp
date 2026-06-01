// =============================================================================
// test_example.cpp
//
// Minimal CTest-compatible test. Return 0 = pass, non-zero = fail.
// Replace the body of this file with your actual test logic, or delete it
// and add your own test_*.cpp files following the same pattern.
// =============================================================================

#include <iostream>

// A trivial helper — replace with calls to your real library code.
static int add(int a, int b)
{
    return a + b;
}

int main()
{
    bool allPassed = true;

    // ── Test cases ──────────────────────────────────────────────────────────
    auto check = [&](const char* name, bool condition)
    {
        if (condition)
        {
            std::cout << "  [PASS] " << name << "\n";
        }
        else
        {
            std::cerr << "  [FAIL] " << name << "\n";
            allPassed = false;
        }
    };

    check("add(1, 2) == 3",   add(1, 2) == 3);
    check("add(0, 0) == 0",   add(0, 0) == 0);
    check("add(-1, 1) == 0",  add(-1, 1) == 0);

    // ────────────────────────────────────────────────────────────────────────
    return allPassed ? 0 : 1;
}
