"""Portable client-scoped HeyGen OpenAPI runner. Python 3.10+, jsonschema 4+."""
import argparse
import json
import os
from pathlib import Path
import re
import sys
import urllib.request
import urllib.error

ROOT = Path(__file__).resolve().parents[1]
SPEC = json.loads((ROOT / 'contracts/openapi.json').read_text(encoding='utf-8'))

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('command', choices=['list', 'contract', 'plan', 'call'])
    parser.add_argument('--client')
    parser.add_argument('--path')
    parser.add_argument('--method', default='GET')
    parser.add_argument('--params', default='{}', help='JSON path parameters')
    parser.add_argument('--query', default='{}', help='JSON query parameters')
    parser.add_argument('--body', type=Path)
    parser.add_argument('--output', type=Path, help='Required for binary/streaming responses')
    parser.add_argument('--confirm-spend', action='store_true')
    parser.add_argument('--idempotency-key')
    args = parser.parse_args()
    method = args.method.lower()
    if args.command == 'list':
        print(json.dumps({p: list(v.keys()) for p, v in SPEC['paths'].items() if p.startswith('/v3/')}, indent=2))
        return
    operation = SPEC['paths'].get(args.path, {}).get(method)
    if not operation:
        raise ValueError('Choose an exact path template and HTTP method from list.')
    if args.command == 'contract':
        print(json.dumps({'operation': operation, 'components': SPEC.get('components', {})}, indent=2))
        return
    if not args.client or not re.fullmatch(r'[a-z0-9][a-z0-9_-]*', args.client):
        raise ValueError('An explicit lowercase client slug is required.')
    body = json.loads(args.body.read_text(encoding='utf-8-sig')) if args.body else None
    request_body = operation.get('requestBody', {})
    schema = request_body.get('content', {}).get('application/json', {}).get('schema')
    if request_body.get('required') and body is None:
        raise ValueError('This endpoint requires a request body.')
    if body is not None:
        if not schema:
            raise ValueError('Use the upload wrapper for multipart endpoints.')
        import jsonschema
        document = dict(SPEC)
        document.update(schema)
        jsonschema.Draft202012Validator(document).validate(body)
    path = args.path
    params = json.loads(args.params)
    query = json.loads(args.query)
    from urllib.parse import quote, urlencode
    for key, value in params.items():
        path = path.replace('{' + key + '}', quote(str(value), safe=''))
    if '{' in path or '}' in path:
        raise ValueError('Missing path parameters.')
    for parameter in operation.get('parameters', []):
        source = query if parameter.get('in') == 'query' else params
        if parameter.get('in') in ('path', 'query') and parameter.get('required') and parameter['name'] not in source:
            raise ValueError('Missing parameter ' + parameter['name'])
    url = 'https://api.heygen.com' + path
    if query:
        url += '?' + urlencode(query, doseq=True)
    if args.command == 'plan':
        print(json.dumps({'client': args.client, 'method': method.upper(), 'url': url, 'body': body, 'pricing': 'Verify current client pricing before approval.'}, indent=2))
        return
    if method != 'get' and not args.confirm_spend:
        raise ValueError('Review plan and obtain approval, then pass --confirm-spend.')
    slug = args.client.upper().replace('-', '_')
    key = os.environ.get('HEYGEN_' + slug + '_API_KEY') or os.environ.get('HEYGEN_API_KEY_' + slug)
    if not key:
        raise ValueError('Missing client-specific API key environment variable.')
    headers = {'X-Api-Key': key, 'Content-Type': 'application/json'}
    if args.idempotency_key:
        headers['Idempotency-Key'] = args.idempotency_key
    request = urllib.request.Request(url, data=json.dumps(body).encode() if body is not None else None, headers=headers, method=method.upper())
    # Redirects must never forward client credentials to another host.
    class NoRedirect(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, *unused):
            return None
    with urllib.request.build_opener(NoRedirect).open(request, timeout=180) as response:
        if args.output:
            with args.output.open('wb') as target:
                import shutil
                shutil.copyfileobj(response, target)
            print(json.dumps({'client': args.client, 'output': str(args.output)}))
        else:
            if 'json' not in response.headers.get('Content-Type', ''):
                raise ValueError('Provide --output for audio or streaming output.')
            print(response.read().decode())

if __name__ == '__main__':
    try:
        main()
    except Exception as error:
        print(json.dumps({'error': str(error)}), file=sys.stderr)
        sys.exit(1)
