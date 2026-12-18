#!/usr/bin/env node

import { readFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { MachineSession } from "../../jsbeeb/src/machine-session.js";

const repoRoot = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
const args = process.argv.slice(2);
const verifyScreenshots = args.includes("--verify-screenshots");
const eventPath = resolve(args.find((arg) => !arg.startsWith("--")) ?? "");
if (!args.some((arg) => !arg.startsWith("--"))) {
    throw new Error("Usage: node ref/interaction/replay.mjs <events.jsonl> [--verify-screenshots]");
}

const lines = (await readFile(eventPath, "utf8")).trim().split(/\r?\n/);
const events = lines.map((line) => JSON.parse(line));
const header = events[0];
if (header?.type !== "header" || header.schema !== "mrmephisto-interaction/v1") {
    throw new Error("Unsupported or missing interaction log header");
}

function state(session) {
    const xs = [...session.memory.read(0x40, 6)];
    const ys = [...session.memory.read(0x46, 6)];
    return {
        player: [...session.memory.read(0x23, 2)],
        animation: session.memory.read(0x5c)[0],
        environment: session.memory.read(0x62)[0],
        collision: session.memory.read(0x63)[0],
        dead: session.memory.read(0x78)[0],
        level: session.memory.read(0x27)[0],
        scoreBytes: [...session.memory.read(0x1d, 4)],
        bonusBytes: [...session.memory.read(0x6d, 3)],
        lives: session.memory.read(0x70)[0],
        demonX: session.memory.read(0x59)[0],
        stairDemons: [[xs[2], ys[2]], [xs[3], ys[3]]],
        objectsX: xs,
        objectsY: ys,
    };
}

function assertEqual(actual, expected, label) {
    if (JSON.stringify(actual) !== JSON.stringify(expected)) {
        throw new Error(`${label} mismatch: expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`);
    }
}

function assertState(actual, expected, label) {
    if (expected && typeof expected === "object" && !Array.isArray(expected)) {
        for (const [key, value] of Object.entries(expected)) {
            assertState(actual?.[key], value, `${label}.${key}`);
        }
        return;
    }
    assertEqual(actual, expected, label);
}

const session = new MachineSession(header.model, {
    discImage: resolve(repoRoot, header.discImage),
});
let frames = 0;
let captures = 0;
let destroyed = false;
let finalState;
try {
    for (const event of events.slice(1)) {
        switch (event.type) {
            case "initialize":
                await session.initialise();
                break;
            case "boot": {
                const output = await session.boot(event.timeoutSecs);
                assertEqual(output, event.output, `seq ${event.seq} boot output`);
                break;
            }
            case "autoboot":
                assertEqual(await session.autoboot(), event.result, `seq ${event.seq} autoboot`);
                break;
            case "keyDown":
                session.keyDown(event.code);
                assertState(state(session), event.state, `seq ${event.seq} keyDown state`);
                break;
            case "keyUp":
                session.keyUp(event.code);
                assertState(state(session), event.state, `seq ${event.seq} keyUp state`);
                break;
            case "runFrames": {
                const result = await session.runFrames(event.requested);
                assertEqual(result.framesRun, event.actual, `seq ${event.seq} frame count`);
                if (!result.completed) {
                    throw new Error(`seq ${event.seq} stopped before a painted frame boundary`);
                }
                if (event.completed !== undefined) {
                    assertEqual(result.completed, event.completed, `seq ${event.seq} frame completion`);
                }
                if (event.paintFrame !== undefined) {
                    assertEqual(session.frameCount, event.paintFrame, `seq ${event.seq} painted frame`);
                }
                frames += result.framesRun;
                assertState(state(session), event.state, `seq ${event.seq} frame state`);
                break;
            }
            case "observe":
                assertState(state(session), event.state, `seq ${event.seq} observation`);
                break;
            case "capture": {
                assertState(state(session), event.state, `seq ${event.seq} capture state`);
                if (event.paintFrame !== undefined) {
                    assertEqual(session.frameCount, event.paintFrame, `seq ${event.seq} capture frame`);
                }
                if (verifyScreenshots) {
                    const actual = Buffer.from(await session.screenshot());
                    const expected = await readFile(resolve(dirname(eventPath), event.path));
                    assertEqual(actual.equals(expected), true, `seq ${event.seq} screenshot`);
                }
                captures++;
                break;
            }
            case "decision":
                if (event.level !== undefined) assertEqual(state(session).level, event.level, `seq ${event.seq} level`);
                if (event.scoreBytes !== undefined) assertEqual(state(session).scoreBytes, event.scoreBytes, `seq ${event.seq} score`);
                break;
            case "destroy":
                finalState = state(session);
                session.destroy();
                destroyed = true;
                break;
            case "error":
                throw new Error(`Recorded attempt ended with error at seq ${event.seq}: ${event.message}`);
            default:
                throw new Error(`Unsupported event type at seq ${event.seq}: ${event.type}`);
        }
    }
} finally {
    if (!destroyed) {
        finalState = state(session);
        session.destroy();
    }
}

console.log(JSON.stringify({ replayedEvents: events.length, explicitFrames: frames, captures, finalState }));
