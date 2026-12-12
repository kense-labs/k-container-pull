namespace container_pull;
import std;
import net;
import .internal.pull_registry;
import .internal.pull_hash;
struct Layer { digest: u8[..71], size: i64 }
struct Progress { next: i64 = 0, bytes: i64 = 0, total: i64 = 0, plan: u8[..64] = "" }
fn pull_diagnostic(rc: i64) -> const u8[:] {
    if rc == 6 { return "invalid progress or changed manifest"; } if rc == 7 { return "image budget exceeded"; }
    if rc == 8 { return "pull complete"; } return pull_registry::registry_diagnostic(rc);
}
fn check(layers: const Layer[:], budget: i64, p: const Progress&, data: const u8[:], candidate: Progress&) -> i64 {
    if layers.len > 64 || budget < 0 || budget > 67108864 { return 1; }
    if p.next < 0 || p.next > layers.len || p.bytes != data.len { return 6; }
    var manifest = str(""); var total = 0; var pos = 0;
    for i in layers.len {
        let layer = layers[i];
        if !pull_registry::valid_digest(layer.digest) || layer.size < 0 { return 1; }
        if layer.size > budget - total { return 7; }
        total += layer.size; manifest.append(str(layer.digest, "/", layer.size, "\n"));
        if i < p.next {
            if pos + layer.size > data.len || pull_hash::sha256_hex(data[pos..pos + layer.size])[..] != layer.digest[7..] { return 6; }
            pos += layer.size;
        }
    }
    let plan = pull_hash::sha256_hex(manifest);
    if pos != data.len || (p.next > 0 && (p.plan[..] != plan[..] || p.total != total)) || (p.next == 0 && (p.plan.len != 0 || p.total != 0)) { return 6; }
    if p.next == layers.len { return 8; }
    candidate = Progress { p.next + 1, p.bytes + layers[p.next].size, total, plan }; return 0;
}
// Commit one downloaded layer, rechecking the previous prefix before appending.
fn accept_blob(layers: const Layer[:], budget: i64, p: Progress&, data: u8[>..]&, body: const u8[:]) -> i64 {
    var candidate = Progress { .. }; let rc = check(layers, budget, p, data, candidate); if rc != 0 { return rc; }
    let current = layers[p.next]; let code = pull_registry::verify_blob(body, current.digest, current.size, data);
    if code == 0 { p = candidate; } return code;
}
// One fresh socket per step. A failed layer can be retried with a new socket.
fn pull_layers(fd: i64, host: const u8[:], repo: const u8[:], layers: const Layer[:], budget: i64, timeout: i64, p: Progress&, data: u8[>..]&) -> i64 {
    if fd <= 0 { return 1; } var candidate = Progress { .. };
    let rc = check(layers, budget, p, data, candidate); if rc != 0 { net::close(fd); return rc; }
    let current = layers[p.next]; let code = pull_registry::get_blob(fd, host, repo, current.digest, current.size, timeout, data);
    if code == 0 { p = candidate; } return code;
}
