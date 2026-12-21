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

inline fn available(lim: Limiter, now_tick: i64) -> i64 {
    if lim.burst < 1 || lim.rate_per_tick < 0 || lim.tokens < 0 || lim.tokens > lim.burst || now_tick < lim.last_tick {
        return -1;
    }
    return io_limiter_core::refill_capped(lim.tokens, lim.burst, lim.rate_per_tick, now_tick - lim.last_tick);
}

inline fn take_up_to(lim: Limiter&, now_tick: i64, max_bytes: i64, granted: i64&) -> i64 {
    granted = 0;
    if lim.burst < 1 || lim.rate_per_tick < 0 || lim.tokens < 0 || lim.tokens > lim.burst || max_bytes < 0 {
        return 1;
    }
    if now_tick < lim.last_tick {
        return 2;
    }
    lim.tokens = io_limiter_core::refill_capped(lim.tokens, lim.burst, lim.rate_per_tick, now_tick - lim.last_tick);
    lim.last_tick = now_tick;
    let take = if max_bytes < lim.tokens { max_bytes } else { lim.tokens };
    lim.tokens -= take;
    lim.consumed_total += take;
    granted = take;
    return 0;
}

inline fn refund(lim: Limiter&, bytes: i64) -> i64 {
    if lim.burst < 1 || lim.rate_per_tick < 0 || lim.tokens < 0 || lim.tokens > lim.burst || bytes < 0 {
        return -1;
    }
    let room = lim.burst - lim.tokens;
    let added = if bytes < room { bytes } else { room };
    lim.tokens += added;
    lim.consumed_total = if added < lim.consumed_total { lim.consumed_total - added } else { 0 };
    return added;
}

inline fn reset(lim: Limiter&, now_tick: i64) -> i64 {
    if lim.burst < 1 || lim.rate_per_tick < 0 {
        return 1;
    }
    lim.tokens = lim.burst;
    lim.last_tick = now_tick;
    lim.consumed_total = 0;
    return 0;
}
