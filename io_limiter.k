namespace io_limiter;
import std;
import .internal.io_limiter_core;

struct Limiter {
    burst:          i64 = 16,
    rate_per_tick:  i64 = 4,
    tokens:         i64 = 16,
    last_tick:      i64 = 0,
    consumed_total: i64 = 0,
}

inline fn limiter_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid limiter config or request"; }
    if rc == 2 { return "clock regression"; }
    return "quota exhausted";
}

inline fn take_quota(lim: Limiter&, now_tick: i64, bytes: i64, granted: i64&) -> i64 {
    granted = 0;
    if lim.burst < 1 || lim.rate_per_tick < 0 || lim.tokens < 0 || lim.tokens > lim.burst || bytes < 0 {
        return 1;
    }
    if now_tick < lim.last_tick {
        return 2;
    }
    let dt = now_tick - lim.last_tick;
    lim.tokens = io_limiter_core::refill_capped(lim.tokens, lim.burst, lim.rate_per_tick, dt);
    lim.last_tick = now_tick;
    if bytes > lim.tokens {
        return 3;
    }
    lim.tokens -= bytes;
    lim.consumed_total += bytes;
    granted = bytes;
    return 0;
}

inline fn wait_ticks_for(lim: Limiter, bytes: i64) -> i64 {
    if bytes <= lim.tokens { return 0; }
    return io_limiter_core::ticks_needed(bytes - lim.tokens, lim.rate_per_tick);
}
