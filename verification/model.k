import std;
import container_pull from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let a = container_pull::Layer { "sha256:ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", 3 };
    let b = container_pull::Layer { "sha256:2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824", 5 };
    var k = 0; let bodies = ["abc", "hello", "bad", "wrong", ""];
    for initial in 3 { for mode in 5 { for budget in [7, 8, 9] { for j in bodies.len {
        var p = container_pull::Progress { .. }; var data = str("");
        for i in initial { assert(container_pull::accept_blob([a, b], 9, p, data, bodies[i]) == 0); }
        if mode == 1 { p.bytes += 1; } if mode == 2 { p.plan = "wrong"; }
        if mode == 3 && data.len > 0 { data[0] ^= 1; }
        let saved = p; let old = str(data);
        let layers = [a, if mode == 4 { a } else { b }];
        let rc = container_pull::accept_blob(layers, budget, p, data, bodies[j]);
        let expect_a = initial == 0 || mode == 4;
        let expected = if mode == 1 || (mode == 3 && initial > 0) { 6 } else if budget == 7 && mode != 4 { 7 } else if mode == 2 || (initial > 0 && mode >= 3) { 6 } else if initial == 2 { 8 } else if (expect_a && j == 0) || (!expect_a && j == 1) { 0 } else if (expect_a && j == 2) || (!expect_a && j == 3) { 4 } else { 3 };
        var post = data[..] == old[..] && p.next == saved.next && p.bytes == saved.bytes && p.total == saved.total && p.plan[..] == saved.plan[..];
        if expected == 0 { post = data[..] == str(old, bodies[j]) && p.next == initial + 1 && p.bytes == data.len && p.total == (if mode == 4 { 6 } else { 8 }) && p.plan.len == 64; }
        law(k, expected == 0, rc == 0, rc == expected && post); k += 1;
    } } } }
}
