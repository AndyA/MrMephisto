import { createRequire } from "node:module";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

import diskConfig from "./jsbeeb.config.mjs";

const port = Number(process.env.JSBEEB_PORT ?? 5173);
if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error("JSBEEB_PORT must be an integer from 1 to 65535");
}

const require = createRequire(resolve("package.json"));
const { createServer } = await import(pathToFileURL(require.resolve("vite")).href);
const diskUrl = `http://127.0.0.1:${port}/MrMephisto.ssd`;
const server = await createServer({
    ...diskConfig,
    server: {
        host: "127.0.0.1",
        port,
        strictPort: true,
        open: `/?disc1=${diskUrl}&autoboot`,
    },
});
await server.listen();
server.printUrls();
server.openBrowser();
