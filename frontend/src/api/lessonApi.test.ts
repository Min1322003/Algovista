import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { generateLocalLearnerId, lessonApi } from "./lessonApi";

describe("lesson API security", () => {
  let fetchMock: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    fetchMock = vi.fn();
    vi.stubGlobal("fetch", fetchMock);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("gets a CSRF token and sends it with progress mutations", async () => {
    fetchMock
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ token: "csrf-value", headerName: "X-CSRF-TOKEN" }),
      })
      .mockResolvedValueOnce({
        ok: true,
        text: async () => JSON.stringify({ lessonId: "dijkstra" }),
      });

    await lessonApi.start("dijkstra");

    expect(fetchMock).toHaveBeenNthCalledWith(
      1,
      "/api/auth/csrf",
      expect.objectContaining({ credentials: "same-origin" }),
    );
    const [, options] = fetchMock.mock.calls[1] as unknown as [string, RequestInit];
    const sentHeaders = new Headers(options.headers);
    expect(sentHeaders.get("X-CSRF-TOKEN")).toBe("csrf-value");
    expect(options.method).toBe("POST");
    expect(options.credentials).toBe("same-origin");
  });

  it("seeks to a completed activity with a CSRF-protected progress mutation", async () => {
    fetchMock
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ token: "csrf-value", headerName: "X-CSRF-TOKEN" }),
      })
      .mockResolvedValueOnce({
        ok: true,
        text: async () => JSON.stringify({ lessonId: "dijkstra" }),
      });

    await lessonApi.seek("dijkstra", 2);

    expect(fetchMock).toHaveBeenNthCalledWith(
      2,
      "/api/lessons/dijkstra/seek",
      expect.objectContaining({
        method: "POST",
        body: JSON.stringify({ position: 2 }),
      }),
    );
  });

  it("generates a local identity when randomUUID is unavailable", () => {
    vi.stubGlobal("crypto", {
      getRandomValues: (bytes: Uint8Array) => {
        bytes.fill(165);
        return bytes;
      },
    });

    expect(generateLocalLearnerId()).toBe("a5".repeat(16));
  });
});
