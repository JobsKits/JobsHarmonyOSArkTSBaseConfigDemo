import { http } from '@kit.NetworkKit';

export interface NetworkResult {
  method: string;
  status: number;
  milliseconds: number;
  headers: string;
  body: string;
}

export const availableMethods: string[] = ['GET', 'POST', 'PUT', 'DELETE', 'HEAD', 'OPTIONS'];

function nativeMethod(method: string): http.RequestMethod {
  switch (method) {
    case 'POST': return http.RequestMethod.POST;
    case 'PUT': return http.RequestMethod.PUT;
    case 'DELETE': return http.RequestMethod.DELETE;
    case 'HEAD': return http.RequestMethod.HEAD;
    case 'OPTIONS': return http.RequestMethod.OPTIONS;
    default: return http.RequestMethod.GET;
  }
}

export function acceptsJson(method: string): boolean {
  return method === 'POST' || method === 'PUT';
}

export function localResponse(method: string, body: string, fail: boolean): NetworkResult {
  const headers = 'content-type: application/json';
  if (fail) return { method, status: 503, milliseconds: 0, headers, body: '{"error":"fixture unavailable"}' };
  if (method === 'POST') {
    try {
      const parsed = JSON.parse(body) as Object;
      return { method, status: 201, milliseconds: 0, headers, body: JSON.stringify(parsed, null, 2) };
    } catch {
      return { method, status: 400, milliseconds: 0, headers, body: '{"error":"invalid JSON"}' };
    }
  }
  return { method, status: 200, milliseconds: 0, headers, body: '{"items":[{"id":1,"title":"Jobs"},{"id":2,"title":"HarmonyOS"}]}' };
}

export class NetworkRun {
  private requests: http.HttpRequest[] = [];
  private cancelled = false;

  async request(url: string, method: string, body: string, useDemoHeader: boolean): Promise<NetworkResult> {
    if (this.cancelled) throw new Error('Request cancelled');
    const started = Date.now();
    const options: http.HttpRequestOptions = {
      method: nativeMethod(method),
      connectTimeout: 8000,
      readTimeout: 10000,
      usingCache: false,
      expectDataType: http.HttpDataType.STRING,
      maxLimit: 1024 * 1024
    };
    if (useDemoHeader) {
      options.header = { 'Content-Type': 'application/json', 'X-Jobs-Demo': 'HarmonyOS' };
    } else if (acceptsJson(method)) {
      options.header = { 'Content-Type': 'application/json' };
    }
    if (acceptsJson(method)) options.extraData = body;
    const request = http.createHttp();
    this.requests.push(request);
    try {
      const response = await request.request(url, options);
      const text = typeof response.result === 'string' ? response.result : JSON.stringify(response.result) || '';
      return {
        method,
        status: response.responseCode,
        milliseconds: Date.now() - started,
        headers: (JSON.stringify(response.header, null, 2) || '{}').slice(0, 4500),
        body: text.slice(0, 7000)
      };
    } catch (error) {
      throw error as Error;
    } finally {
      this.release(request);
    }
  }

  private release(request: http.HttpRequest): void {
    const index = this.requests.indexOf(request);
    if (index < 0) return;
    this.requests.splice(index, 1);
    try { request.destroy(); } catch {}
  }

  cancel(): void {
    this.cancelled = true;
    this.requests.slice().forEach(request => this.release(request));
  }
}
