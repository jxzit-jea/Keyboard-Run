#!/usr/bin/env node
// Keyboard Run MCP server (stdio). Exposes only the fixed tools in tools.mjs: no shell, no paths outside this clone.
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { createCore } from './core.mjs';
import { TOOLS } from './tools.mjs';
import { clip } from './util.mjs';

const core = await createCore();
const server = new McpServer({ name: 'keyboard-run', version: '1.0.0' });

for (const [name, [description, shape, handler]] of Object.entries(TOOLS)) {
  server.registerTool(name, { description, inputSchema: shape }, async (args) => {
    try {
      const result = await handler(core, args ?? {});
      const note = name === 'fetch_remote_changes' || name === 'get_project_context' ? null : await core.git.autoSync().catch(() => null);
      return { content: [{ type: 'text', text: clip(JSON.stringify(note ? { ...result, sync_note: note } : result, null, 2), 90000) }] };
    } catch (e) {
      return { content: [{ type: 'text', text: `Error: ${e.message}` }], isError: true };
    }
  });
}

await server.connect(new StdioServerTransport());
