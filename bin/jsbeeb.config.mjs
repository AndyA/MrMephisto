import { readFile } from "node:fs/promises";

const diskPath = process.env.MR_MEPHISTO_SSD;
if (!diskPath) {
    throw new Error("MR_MEPHISTO_SSD must identify the disk image");
}

export default {
    plugins: [{
        name: "mr-mephisto-disk",
        configureServer(server) {
            server.middlewares.use(async (request, response, next) => {
                if (new URL(request.url, "http://localhost").pathname !== "/MrMephisto.ssd") {
                    return next();
                }
                if (request.method !== "GET" && request.method !== "HEAD") {
                    response.writeHead(405, { Allow: "GET, HEAD" });
                    return response.end();
                }
                try {
                    const disk = await readFile(diskPath);
                    response.writeHead(200, {
                        "Cache-Control": "no-store",
                        "Content-Length": disk.length,
                        "Content-Type": "application/octet-stream",
                    });
                    response.end(request.method === "HEAD" ? undefined : disk);
                } catch (error) {
                    console.error(`Unable to serve ${diskPath}:`, error);
                    response.writeHead(500);
                    response.end("Unable to read disk image");
                }
            });
        },
    }],
};
