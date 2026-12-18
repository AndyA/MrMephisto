import assert from "node:assert/strict";
import { once } from "node:events";
import { readFile } from "node:fs/promises";
import { createServer } from "node:http";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

test("serves only the configured disk image", async (t) => {
    const diskPath = fileURLToPath(new URL("../ref/files/Mephis_", import.meta.url));
    const previousPath = process.env.MR_MEPHISTO_SSD;
    process.env.MR_MEPHISTO_SSD = diskPath;
    t.after(() => {
        if (previousPath === undefined) delete process.env.MR_MEPHISTO_SSD;
        else process.env.MR_MEPHISTO_SSD = previousPath;
    });

    const { default: config } = await import("../bin/jsbeeb.config.mjs");
    let middleware;
    config.plugins[0].configureServer({ middlewares: { use: (handler) => { middleware = handler; } } });
    const server = createServer((request, response) => {
        middleware(request, response, () => {
            response.writeHead(404);
            response.end();
        });
    });
    server.listen(0, "127.0.0.1");
    await once(server, "listening");
    t.after(() => new Promise((resolve, reject) => {
        server.close((error) => error ? reject(error) : resolve());
    }));

    const url = `http://127.0.0.1:${server.address().port}/MrMephisto.ssd`;
    const disk = await readFile(diskPath);
    const response = await fetch(`${url}?test=1`);
    assert.equal(response.status, 200);
    assert.equal(response.headers.get("cache-control"), "no-store");
    assert.equal(response.headers.get("content-length"), String(disk.length));
    assert.deepEqual(Buffer.from(await response.arrayBuffer()), disk);

    const head = await fetch(url, { method: "HEAD" });
    assert.equal(head.status, 200);
    assert.equal((await head.arrayBuffer()).byteLength, 0);
    assert.equal((await fetch(url, { method: "POST" })).status, 405);
    assert.equal((await fetch(`${url}/other`)).status, 404);
});
