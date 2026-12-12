import std;
import container_pull from "..";
import net;
fn main() {
    let a = container_pull::Layer { "sha256:ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", 3 };
    let b = container_pull::Layer { "sha256:2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824", 5 };
    let layers = [a, b]; var p = container_pull::Progress { .. }; var data = str("");
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0); defer net::close(l);
    for i in 5 {
        let c = net::connect_tcp("127.0.0.1", net::local_port(l), 1000); assert(c > 0);
        let peer = net::accept(l, 1000); assert(peer > 0 && net::set_timeout(peer, 1000, 1000)); defer net::close(peer);
        let body = if i == 0 { "abc" } else if i == 1 { "wrong" } else { "hello" };
        if i != 2 && i != 4 { assert(net::write_all(peer, str("HTTP/1.1 200 OK\r\nContent-Length: ", body.len, "\r\n\r\n", body))); }
        let rc = container_pull::pull_layers(c, "localhost", "example/demo", layers, 8, if i == 2 { 15 } else { 1000 }, p, data);
        let expected = [0, 4, 5, 0, 8]; assert(rc == expected[i] && p.next == (if i < 3 { 1 } else { 2 }) && p.bytes == data.len && p.total == 8 && data[..] == (if i < 3 { "abc" } else { "abchello" }));
        var req = str(""); loop { let n = net::read(peer, req, 512); assert(n >= 0); if n == 0 { break; } }
        if i == 4 { assert(req.len == 0); } else { assert(starts_with(req, str("GET /v2/example/demo/blobs/", if i == 0 { a.digest[..] } else { b.digest[..] }, " HTTP/1.1"))); }
    }
    data[0] ^= 1; assert(container_pull::accept_blob(layers, 8, p, data, "") == 6);
    assert(container_pull::pull_diagnostic(8) == "pull complete"); print("E2E OK");
}
