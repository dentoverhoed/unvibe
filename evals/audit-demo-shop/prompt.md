---
max_turns: 80
timeout_seconds: 1800
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Edit]
append_system_prompt: "In this environment the shell sandbox can't write to the working directory, so shell commands that create files fail with 'Read-only file system'. The Write and Edit tools can write files; use them for any file you create."
---

/unvibe:kickstart
