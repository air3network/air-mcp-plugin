# AIR Agent plugins

![AIR Agent](docs/assets/banner.png)

Plugins that connect agent runtimes to **AIR Agent MCP**, the hosted MCP server at
`https://agents.mcp.air3.com`. Once the user signs in with their AIR account (Moca Network), the agent
can show their AIR credentials and share proofs from them, find products and buy them through
checkout with the user's approval, manage cards, spending limits, orders and refunds, and, for
Intent Network closed-beta users, post purchase requests and accept merchants' private offers.

The plugins hold no code: each is a manifest, the server's address, the server's skills and a tool
list. The server serves the tools.

| Runtime | Package | Install | Docs |
|---|---|---|---|
| Hermes | [`packages/hermes`](packages/hermes) | `hermes plugins install air3network/air-mcp-plugin#packages/hermes` | [README](packages/hermes/README.md) |
| OpenClaw | [`packages/openclaw`](packages/openclaw) | `openclaw plugins install @air3/air-agent` (ClawHub) | [README](packages/openclaw/README.md) |

Both packages have the same name (`air-agent`) and version, the same MCP server name (`air`), and the
same 46 tools: [TOOLS.md](packages/hermes/TOOLS.md).

## Layout

```
air-mcp-plugin/
├── packages/
│   ├── hermes/              Agent Plugins v1: plugin.json + mcp.json, skills/, TOOLS.md, LICENSE
│   └── openclaw/            Codex-format bundle: .codex-plugin/plugin.json + .mcp.json, skills/, TOOLS.md, LICENSE
└── docs/                    Hermes catalog entry draft and PR text, assets/ (logo, banner),
                             screenshots/ (the catalog gallery)
```

Each package has to stand alone: Hermes installs only its folder (a sparse checkout of
`packages/hermes`), and ClawHub publishes only `packages/openclaw`. So both hold their own copy of
`skills/`, `TOOLS.md` and `LICENSE`, and those copies are identical. The skills' note covers both
runtimes' tool names and sign-in commands.

Why two manifest formats: OpenClaw reads Hermes's Agent Plugins v1 layout too, but ClawHub only
publishes a bundle with a client marker such as `.codex-plugin/`. In one folder, that marker would
make OpenClaw read `.mcp.json` instead of `mcp.json`. Separate folders keep each runtime on its own
format.

## Development

There is no build step and no test suite. Check each package with its runtime's own tool:

```bash
hermes plugins validate packages/hermes
```

```bash
clawhub package publish packages/openclaw --family bundle-plugin --owner air3 \
  --name @air3/air-agent --display-name "AIR Agent" --version 0.2.0 --dry-run
```

To change a skill, `TOOLS.md` or the license, edit it in one package and copy it to the other (the
license also to the repository root):

```bash
cp -R packages/hermes/skills packages/hermes/TOOLS.md packages/hermes/LICENSE packages/openclaw/
```

Then check the copies match (no output means they do):

```bash
diff -r packages/hermes/skills packages/openclaw/skills && cmp packages/hermes/TOOLS.md packages/openclaw/TOOLS.md
```

When the server changes its tools or skills:

- **Skills.** The skills are the server's own (`skills/` in its source, also served as
  `skill://<name>/SKILL.md`), with one note added under the frontmatter of each `SKILL.md`. Copy the
  new text in and keep the note. Also keep two rules if the server's text differs: ask the user before
  each bug report (`air`), and trigger the shopping skills only for AIR (the `description` of
  `air-spend` and `air-intent`).
- **Tools.** Update the table in `TOOLS.md`: one row per tool, its access (*read*, *write*, or
  *write, irreversible* from the tool's `readOnlyHint` and `destructiveHint`), a one-line summary and
  its required inputs, and the counts at the top. Beta-only tools go under the Intent Network heading.


## License

The MIT license in [LICENSE](LICENSE) covers the plugins only: the files in this repository (the
manifests, MCP configs, skills, TOOLS.md and docs). Each package carries its own copy.

It does **not** cover AIR Agent MCP, the remote server at `https://agents.mcp.air3.com`: not its
code, the tools and data it serves, or the AIR Agent Console and other AIR services the plugins
connect to. Those are not part of these plugins, are not licensed under MIT, and are governed by
AIR's own terms.
