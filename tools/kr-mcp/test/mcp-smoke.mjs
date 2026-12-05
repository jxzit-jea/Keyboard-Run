// Starts the real MCP server over stdio exactly like Claude Desktop does, lists tools and runs read-only calls.
// Usage: node tools/kr-mcp/test/mcp-smoke.mjs   (exit 0 = OK)
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js';
import { fileURLToPath } from 'node:url';
import { TOOLS } from '../src/tools.mjs';

const server = fileURLToPath(new URL('../src/server.mjs', import.meta.url));
const client = new Client({ name: 'kr-smoke', version: '1.0.0' });
await client.connect(new StdioClientTransport({ command: process.execPath, args: [server], stderr: 'inherit' }));
const fail = (m) => { console.error(`FAIL ${m}`); process.exitCode = 1; };
const call = async (name, args = {}) => { const r = await client.callTool({ name, arguments: args }); return { error: !!r.isError, text: r.content[0].text }; };

const { tools } = await client.listTools();
const missing = Object.keys(TOOLS).filter((n) => !tools.some((t) => t.name === n));
missing.length ? fail(`missing tools: ${missing}`) : console.log(`PASS server started, ${tools.length} tools listed`);

const b = await call('get_current_branch');
b.error ? fail(b.text) : console.log(`PASS get_current_branch -> ${JSON.parse(b.text).branch}`);
const s = await call('get_repository_status');
s.error ? fail(s.text) : console.log('PASS get_repository_status');
const bad = await call('inspect_file_diff', { path: '../../outside.txt' });
bad.error && /outside/.test(bad.text) ? console.log('PASS path outside repository rejected') : fail('outside path was not rejected');
const doc = await call('read_project_documentation', { name: 'Dashboard' });
doc.error ? fail(doc.text) : console.log('PASS read_project_documentation (vault readable)');
const gh = await call('get_active_tasks');
gh.error ? fail(`GitHub access: ${gh.text}`) : console.log(`PASS GitHub reachable (${JSON.parse(gh.text).tasks.length} open tasks)`);
await client.close();
console.log(process.exitCode ? 'SMOKE TEST FAILED' : 'SMOKE TEST OK');
