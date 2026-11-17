"""Original 98-task bash/finish protocol with host-side model calls and isolation."""
import json
import os
import subprocess
import time
import urllib.error
import urllib.request

from protocol import SYSTEM, TOOLS


def truncate(text, limit=30000):
    if len(text) <= limit:
        return text
    half = limit // 2
    return text[:half] + '\n\n[... %d characters omitted ...]\n\n' % (len(text) - limit) + text[-half:]


def agent_loop(prompt, user, env, max_steps, sandbox):
    url, key, model = (os.environ[name] for name in ('LLM_URL', 'LLM_KEY', 'MODEL'))
    messages = [{'role': 'system', 'content': SYSTEM}, {'role': 'user', 'content': prompt}]
    started = time.time()
    budget = sandbox.task.get('timeout_sec', 1500)
    steps, tokens, filter_retries = 0, 0, 0
    end, response_finish, refused, summary = None, None, False, ''
    nudged = False

    def chat():
        nonlocal filter_retries
        body = json.dumps({'model': model, 'messages': messages, 'tools': TOOLS,
                           'max_tokens': 32768}).encode()
        last, filtered = '', 0
        for attempt in range(12):
            try:
                req = urllib.request.Request(url, data=body, headers={
                    'Authorization': 'Bearer ' + key, 'Content-Type': 'application/json'})
                with urllib.request.urlopen(req, timeout=300) as response:
                    reply = json.load(response)
                if ((reply.get('choices') or [{}])[0].get('finish_reason') == 'content_filter'
                        and filtered < 5):
                    filtered += 1
                    filter_retries += 1
                    time.sleep(3 * filtered)
                    continue
                return reply
            except urllib.error.HTTPError as exc:
                last = 'HTTP %d: %s' % (exc.code, exc.read(500).decode('utf-8', 'replace'))
                if exc.code in (401, 402, 403, 404) or (exc.code == 400 and 'reasoning_content' not in last):
                    break
            except Exception as exc:
                last = type(exc).__name__ + ': ' + str(exc)
            time.sleep(min(60, 5 * 2 ** attempt))
        raise RuntimeError('channel error: ' + last)

    try:
        while steps < max_steps and time.time() - started < budget:
            reply = chat()
            choice = reply['choices'][0]
            message = choice['message']
            response_finish = choice.get('finish_reason')
            refused = bool(message.get('refusal')) or response_finish == 'content_filter'
            tokens += (reply.get('usage') or {}).get('total_tokens', 0) or 0
            keep = {'role': 'assistant', 'content': message.get('content') or ''}
            for field in ('reasoning_content', 'reasoning_details', 'anthropic_content',
                          'openai_response_output', 'tool_calls'):
                if field in message and message[field] is not None:
                    keep[field] = message[field]
            messages.append(keep)
            steps += 1
            calls = keep.get('tool_calls') or []
            if not calls:
                if response_finish in ('content_filter', 'length'):
                    end = response_finish
                    break
                if nudged:
                    end = 'no_tool_call'
                    break
                nudged = True
                messages.append({'role': 'user',
                                 'content': 'If the task is complete, call the finish tool. Otherwise, continue working.'})
                continue
            done = False
            for call in calls:
                name = call['function']['name']
                try:
                    args = json.loads(call['function'].get('arguments') or '{}')
                except ValueError:
                    args = {}
                if name == 'finish':
                    output, done, end = 'ok', True, 'finish'
                    summary = args.get('summary', '')
                elif name == 'bash':
                    timeout = max(1, min(int(args.get('timeout') or 180), 600))
                    try:
                        result = sandbox.execute(args.get('command', ''), user, env, timeout)
                        output = truncate(result.stdout + result.stderr) + '\n[exit code: %d]' % result.returncode
                    except subprocess.TimeoutExpired:
                        output = '[command timed out after %ds]\n[exit code: 124]' % timeout
                else:
                    output = 'unknown tool ' + name
                messages.append({'role': 'tool', 'tool_call_id': call['id'], 'content': output})
            if done:
                break
    except Exception as exc:
        end = ('error: ' + str(exc))[:300]
    return {'steps': steps, 'tokens': tokens, 'end': end or ('max_steps' if steps >= max_steps else 'budget'),
            'model': model, 'response_finish': response_finish, 'refused': refused,
            'summary': summary, 'filter_retries': filter_retries}, messages
