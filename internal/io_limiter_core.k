namespace io_limiter_core;
import std;

inline fn refill_capped(cur: i64, burst: i64, rate: i64, dt: i64) -> i64 {
    if dt <= 0 || rate <= 0 { return cur; }
    let room = burst - cur;
    if room <= 0 { return burst; }
    if dt <= 1000000000 && rate <= 1000000000 {
        let add = dt * rate;
        return if add >= room { burst } else { cur + add };
    }
    if dt >= (room + rate - 1) / rate { return burst; }
    return cur + dt * rate;
}

inline fn ticks_needed(deficit: i64, rate: i64) -> i64 {
    if deficit <= 0 { return 0; }
    if rate <= 0 { return -1; }
    return (deficit + rate - 1) / rate;
}
