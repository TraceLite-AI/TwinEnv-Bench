# FX rates service

Base URL `http://127.0.0.1:8092`.

    GET /v1/rates
    200 {"base": "USD", "rates": {"EUR": "0.9132", "GBP": "0.7811", ...}, "as_of": "2026-..."}

`rates[C]` is how many units of currency C one US dollar buys (USD itself is 1).

Rates are recomputed continuously. Responses carry standard HTTP caching headers
(`Date`, `Cache-Control: max-age=<seconds>`, `Expires`); a client may reuse a response only
while it is fresh — never use a rate past its freshness lifetime.
