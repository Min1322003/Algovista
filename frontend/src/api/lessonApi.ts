import type { ActivityView, LessonSession, LessonSummary, SubmitResponse } from "../types/lesson";

export interface AuthStatus {
  authenticated: boolean;
  guest: boolean;
  googleLoginEnabled: boolean;
  displayName: string | null;
  email: string | null;
}

const API = (import.meta.env.VITE_API_BASE_URL || "/api/lessons").replace(/\/$/, "");
const API_ROOT = API.replace(/\/lessons$/, "");

export function generateLocalLearnerId() {
  const browserCrypto = globalThis.crypto;
  if (typeof browserCrypto?.randomUUID === "function") {
    return browserCrypto.randomUUID();
  }
  if (typeof browserCrypto?.getRandomValues === "function") {
    return Array.from(
      browserCrypto.getRandomValues(new Uint8Array(16)),
      (byte) => byte.toString(16).padStart(2, "0"),
    ).join("");
  }
  return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2)}`;
}

function userId() {
  const key = "algovista_user_id";
  let id = localStorage.getItem(key);
  if (!id) {
    id = `learner-${generateLocalLearnerId()}`;
    localStorage.setItem(key, id);
  }
  return id;
}

function headers(init?: HeadersInit) {
  const result = new Headers(init);
  result.set("Content-Type", "application/json");
  if (import.meta.env.VITE_LOCAL_GUEST_ENABLED === "true") {
    result.set("X-User-Id", userId());
    result.set("X-Local-Guest", "true");
  }
  return result;
}

async function csrfToken() {
  let response: Response;
  try {
    response = await fetch(`${API_ROOT}/auth/csrf`, {
      headers: headers(),
      credentials: "same-origin",
    });
  } catch {
    throw new Error(`Cannot reach ${API_ROOT}/auth/csrf. Start the Spring Boot backend and make sure it is ready.`);
  }
  if (!response.ok) {
    throw new Error(`Could not get a security token (${response.status}).`);
  }
  return (await response.json()) as { token: string; headerName: string };
}

async function request<T>(url: string, init: RequestInit = {}): Promise<T> {
  const requestHeaders = headers(init.headers);
  const method = (init.method || "GET").toUpperCase();
  let response: Response;
  if (!["GET", "HEAD", "OPTIONS"].includes(method)) {
    const csrf = await csrfToken();
    requestHeaders.set(csrf.headerName, csrf.token);
  }
  try {
    response = await fetch(url, {
      ...init,
      method,
      headers: requestHeaders,
      credentials: "same-origin",
    });
  } catch {
    throw new Error(`Cannot reach ${url}. Start the Spring Boot backend and make sure it is ready.`);
  }
  const text = await response.text();
  let data:unknown = null;
  if (text) { try { data = JSON.parse(text); } catch { data = text; } }
  if (!response.ok) {
    const message = typeof data === "object" && data !== null && "error" in data ? String((data as {error:unknown}).error) : typeof data === "string" && data ? data : `Request failed (${response.status})`;
    throw new Error(message);
  }
  return data as T;
}

export const lessonApi = {
  auth: () => request<AuthStatus>(`${API_ROOT}/auth/me`),
  list: () => request<LessonSummary[]>(API),
  start: (id: string) =>
    request<LessonSession>(`${API}/${encodeURIComponent(id)}/start`, { method: "POST" }),
  session: (id: string) =>
    request<LessonSession>(`${API}/${encodeURIComponent(id)}/session`),
  seek: (id: string, position: number) =>
    request<LessonSession>(`${API}/${encodeURIComponent(id)}/seek`, {
      method: "POST",
      body: JSON.stringify({ position }),
    }),
  reviewActivity: (id: string, position: number) =>
    request<ActivityView>(`${API}/${encodeURIComponent(id)}/activities/${position}`),
  submit: (id: string, activityId: number, answer: string[]) =>
    request<SubmitResponse>(`${API}/${encodeURIComponent(id)}/submit`, {
      method: "POST",
      body: JSON.stringify({ activityId, answer }),
    }),
  restart: (id: string) =>
    request<LessonSession>(`${API}/${encodeURIComponent(id)}/restart`, { method: "POST" }),
  logout: () => request<void>(`${API_ROOT}/auth/logout`, { method: "POST" }),
};
