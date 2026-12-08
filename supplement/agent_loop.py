import json, os, subprocess, sys, time, urllib.request, urllib.error
from protocol import SYSTEM, TOOLS

def agent_loop(prompt, user, env, max_steps, sandbox):
    url, key, model = os.environ.get("LLM_URL"), os.environ.get("LLM_KEY"), os.environ.get("MODEL")
    if not (url and key and model):
        sys.exit("run_task.py: --mode agent needs LLM_URL, LLM_KEY and MODEL in the environment")
    messages = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": prompt}]

    def chat():
        body = json.dumps({"model": model, "messages": messages, "tools": TOOLS, "max_tokens": 32768})
        error = ""
        for attempt in range(6):
            try:
                req = urllib.request.Request(url, data=body.encode(), headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"})
                with urllib.request.urlopen(req, timeout=300) as response:
                    reply = json.load(response)
                if "choices" in reply:
                    return reply
                error = json.dumps(reply)[:300]
            except urllib.error.HTTPError as exc:
                error = "HTTP %d: %s" % (exc.code, exc.read(300).decode("utf-8", "replace"))
            except Exception as exc:
                error = type(exc).__name__
            time.sleep(5 * (attempt + 1))
        raise RuntimeError("model call failed: " + error)

    def shell(command):
        try:
            done = sandbox.execute(command, user, env, timeout=120)
            out = done.stdout + (("\n[stderr]\n" + done.stderr) if done.stderr.strip() else "") + "\n[exit code %d]" % done.returncode
        except subprocess.TimeoutExpired:
            out = "[command timed out after 120s]"
        return out if len(out) <= 6000 else out[:3000] + "\n...[output truncated]...\n" + out[-2500:]

    steps, tokens, end = 0, 0, "max_steps"
    response_finish, refused = None, False
    try:
        while steps < max_steps:
            reply = chat()
            message = reply["choices"][0]["message"]
            response_finish = reply["choices"][0].get("finish_reason")
            refused = bool(message.get("refusal")) or response_finish == "content_filter"
            tokens += (reply.get("usage") or {}).get("total_tokens", 0)
            keep = {"role": "assistant", "content": message.get("content") or ""}
            for key_name in ("tool_calls", "reasoning_content", "anthropic_content", "openai_response_output"):
                if key_name in message and message[key_name] is not None:
                    keep[key_name] = message[key_name]
            messages.append(keep)
            if not message.get("tool_calls"):
                end = "done"
                break
            for call in message["tool_calls"]:
                try:
                    command = json.loads(call["function"]["arguments"])["command"]
                except Exception:
                    command = None
                messages.append({"role": "tool", "tool_call_id": call["id"],
                                 "content": shell(command) if command else "[invalid arguments: need JSON with a `command` string]"})
            steps += 1
    except Exception as exc:  # the verdict below still tells what state the workspace was left in
        end = ("error: %s" % exc)[:200]
    return {"steps": steps, "tokens": tokens, "end": end, "model": model, "response_finish": response_finish, "refused": refused}, messages
