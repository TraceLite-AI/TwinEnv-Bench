PATH = "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

SYSTEM = ("You are a software engineer working in a terminal on a Linux machine. Use the bash tool to inspect files, "
          "edit them and run things. Work autonomously; there is nobody to ask. When the task is completely done, "
          "reply with a short summary and no tool call.")

TOOLS = [{"type": "function", "function": {
    "name": "bash",
    "description": "Run a bash command on the machine (cwd /workspace, fresh shell each call, 120 s limit). "
                   "Returns stdout, stderr and the exit code.",
    "parameters": {"type": "object", "properties": {"command": {"type": "string"}}, "required": ["command"]}}}]
