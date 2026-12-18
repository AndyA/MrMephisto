import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { existsSync } from "node:fs";
import { mkdtemp, readFile, rm, rmdir, symlink, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { test } from "node:test";
import { setTimeout as delay } from "node:timers/promises";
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

test("launches with the jsbeeb project's Vite configuration", { timeout: 20000 }, async (t) => {
    const jsbeebDir = resolve(process.env.JSBEEB_DIR ?? "../jsbeeb");
    const modules = join(jsbeebDir, "node_modules");
    if (!existsSync(join(modules, "vite", "bin", "vite.js"))) {
        return t.skip("jsbeeb Vite dependency is not installed");
    }

    const fixture = await mkdtemp(join(tmpdir(), "mrmephisto-jsbeeb-"));
    let child;
    t.after(async () => {
        if (child && child.exitCode === null && child.signalCode === null) {
            child.kill("SIGTERM");
            await once(child, "exit");
        }
        for (const name of ["node_modules", "package.json", "vite.config.mjs", "index.html", "browser.js", "opened-url.txt"]) {
            await rm(join(fixture, name), { force: true });
        }
        await rmdir(fixture);
    });
    await symlink(modules, join(fixture, "node_modules"), "dir");
    await writeFile(join(fixture, "package.json"), '{"type":"module"}');
    await writeFile(join(fixture, "index.html"), "<html><body>original</body></html>");
    await writeFile(join(fixture, "browser.js"), `
        import { writeFileSync } from "node:fs";
        writeFileSync("opened-url.txt", process.argv.at(-1));
    `);
    await writeFile(join(fixture, "vite.config.mjs"), `
        export default {
            plugins: [{
                name: "fixture-transform",
                transformIndexHtml: html => html.replace("original", "configured")
            }]
        };
    `);

    const reservation = createServer();
    reservation.listen(0, "127.0.0.1");
    await once(reservation, "listening");
    const port = reservation.address().port;
    await new Promise((resolveClose, reject) => {
        reservation.close((error) => error ? reject(error) : resolveClose());
    });

    const diskPath = fileURLToPath(new URL("../ref/files/Mephis_", import.meta.url));
    const launcher = fileURLToPath(new URL("../bin/jsbeeb-server.mjs", import.meta.url));
    child = spawn(process.execPath, [launcher], {
        cwd: fixture,
        env: {
            ...process.env,
            BROWSER: join(fixture, "browser.js"),
            JSBEEB_PORT: String(port),
            MR_MEPHISTO_SSD: diskPath,
        },
        stdio: ["ignore", "pipe", "pipe"],
    });
    let output = "";
    child.stdout.on("data", (chunk) => { output += chunk; });
    child.stderr.on("data", (chunk) => { output += chunk; });

    const url = `http://127.0.0.1:${port}`;
    let response;
    for (let attempt = 0; attempt < 100; attempt++) {
        if (child.exitCode !== null) throw new Error(`jsbeeb exited: ${output}`);
        try {
            response = await fetch(url);
            break;
        } catch (error) {
            if (error.cause?.code !== "ECONNREFUSED") throw error;
            await delay(100);
        }
    }
    assert.ok(response, `jsbeeb did not start: ${output}`);
    assert.equal(response.status, 200);
    assert.match(await response.text(), /configured/);
    assert.deepEqual(Buffer.from(await (await fetch(`${url}/MrMephisto.ssd`)).arrayBuffer()), await readFile(diskPath));

    const openedUrl = join(fixture, "opened-url.txt");
    for (let attempt = 0; attempt < 50 && !existsSync(openedUrl); attempt++) {
        await delay(100);
    }
    assert.ok(existsSync(openedUrl), `browser was not launched: ${output}`);
    assert.equal(await readFile(openedUrl, "utf8"), `${url}/?disc1=${url}/MrMephisto.ssd&autoboot`);
});
