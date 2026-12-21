import std;
import io_limiter from "..";

fn main() {
    var lim = io_limiter::Limiter { burst: 10, rate_per_tick: 3, tokens: 4, last_tick: 10, consumed_total: 0 };
    var g: i64 = 0;
    // 01: refill 2 ticks (+6 -> 10 capped) and consume 10
    assert(io_limiter::take_quota(lim, 12, 10, g) == 0 && g == 10 && lim.tokens == 0);
    // 02: quota exhausted and clock regression diagnostics
    let rc_q = io_limiter::take_quota(lim, 13, 5, g);
    assert(rc_q == 3 && g == 0 && lim.tokens == 3);
    assert(io_limiter::limiter_diagnostic(rc_q) == "quota exhausted");
    assert(io_limiter::wait_ticks_for(lim, 5) == 1);
    let rc_clk = io_limiter::take_quota(lim, 12, 1, g);
    assert(rc_clk == 2 && io_limiter::limiter_diagnostic(rc_clk) == "clock regression");
    // 03: isolated replay
    var lim2 = io_limiter::Limiter { burst: 5, rate_per_tick: 2, tokens: 1, last_tick: 0, consumed_total: 0 };
    assert(io_limiter::take_quota(lim2, 2, 5, g) == 0 && g == 5 && lim2.tokens == 0);
    // 04: invalid config / negative request & diagnostics
    let rc_inv = io_limiter::take_quota(lim2, 2, -1, g);
    assert(rc_inv == 1 && g == 0);
    assert(io_limiter::limiter_diagnostic(0) == "ok");
    assert(io_limiter::limiter_diagnostic(rc_inv) == "invalid limiter config or request");
    // 05: available, take_up_to, refund, reset
    assert(io_limiter::available(lim2, 4) == 4 && io_limiter::available(lim2, 1) == -1);
    assert(io_limiter::take_up_to(lim2, 4, 10, g) == 0 && g == 4 && lim2.tokens == 0);
    assert(io_limiter::refund(lim2, 3) == 3 && lim2.tokens == 3);
    assert(io_limiter::reset(lim2, 10) == 0 && lim2.tokens == 5 && lim2.last_tick == 10 && lim2.consumed_total == 0);
    print("E2E OK");
}
