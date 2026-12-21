import std;
import io_limiter from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for burst in 2..5 {
        for start_tok in 0..3 {
            for dt in -1..3 {
                for req in 0..6 {
                    let init_tok = if start_tok > burst { burst } else { start_tok };
                    var lim = io_limiter::Limiter { burst: burst, rate_per_tick: 2, tokens: init_tok, last_tick: 5, consumed_total: 0 };
                    let now = 5 + dt;
                    let refilled = if dt < 0 { init_tok } else {
                        let raw = init_tok + dt * 2;
                        if raw > burst { burst } else { raw }
                    };
                    let want = dt >= 0 && req <= refilled;
                    var g: i64 = -1;
                    let rc = io_limiter::take_quota(lim, now, req, g);
                    var ok = lim.tokens >= 0 && lim.tokens <= burst;
                    if want {
                        if rc != 0 || g != req || lim.tokens != refilled - req || lim.consumed_total != req { ok = false; }
                    } else {
                        if rc == 0 || g != 0 || lim.tokens != refilled || lim.consumed_total != 0 { ok = false; }
                    }
                    law(k, want, rc == 0, ok);
                    k += 1;
                }
            }
        }
    }
    for req in 0..8 {
        var lim = io_limiter::Limiter { burst: 6, rate_per_tick: 2, tokens: 1, last_tick: 0, consumed_total: 0 };
        let av = io_limiter::available(lim, 2);
        var g: i64 = 0;
        let rc = io_limiter::take_up_to(lim, 2, req, g);
        let want_g = if req < 5 { req } else { 5 };
        let ref_n = io_limiter::refund(lim, 2);
        let want_ref = if 2 < (6 - (5 - want_g)) { 2 } else { 6 - (5 - want_g) };
        let ok = av == 5 && rc == 0 && g == want_g && ref_n == want_ref && io_limiter::reset(lim, 5) == 0 && lim.tokens == 6 && lim.consumed_total == 0;
        law(k, true, ok, ok);
        k += 1;
    }
}
