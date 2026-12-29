"""Measure catalog API latency sequentially and with 50 concurrent requests.

Run after the Engine 2 API and MySQL are available:
    python gate4_api_kpi_benchmark.py

This script only sends GET requests and prints JSON results. It does not modify data.
"""
import argparse
import concurrent.futures
import json
import statistics
import threading
import time
import urllib.request


def fetch(url: str, timeout: float, barrier=None):
    if barrier is not None:
        barrier.wait(timeout=timeout)
    started = time.perf_counter()
    request = urllib.request.Request(url, headers={"Accept": "application/json"})
    with urllib.request.urlopen(request, timeout=timeout) as response:
        status = response.status
        payload = json.loads(response.read().decode("utf-8"))
    elapsed_ms = (time.perf_counter() - started) * 1000
    count = payload.get("count")
    if count is None and isinstance(payload.get("places"), list):
        count = len(payload["places"])
    return {"status": status, "latency_ms": round(elapsed_ms, 3), "count": count}


def summarize(results):
    values = sorted(item["latency_ms"] for item in results)
    p95_index = max(0, int(0.95 * len(values) + 0.999999) - 1)
    return {
        "requests": len(results),
        "all_http_200": all(item["status"] == 200 for item in results),
        "min_ms": values[0],
        "mean_ms": round(statistics.fmean(values), 3),
        "p95_ms": values[p95_index],
        "max_ms": values[-1],
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", default="http://localhost:5000/api/v1/places")
    parser.add_argument("--requests", type=int, default=100)
    parser.add_argument("--concurrent", type=int, default=50)
    parser.add_argument("--timeout", type=float, default=20)
    args = parser.parse_args()

    first = fetch(args.url, args.timeout)
    sequential = [first]
    sequential.extend(fetch(args.url, args.timeout) for _ in range(args.requests - 1))

    barrier = threading.Barrier(args.concurrent)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.concurrent) as pool:
        futures = [pool.submit(fetch, args.url, args.timeout, barrier)
                   for _ in range(args.concurrent)]
        parallel = [future.result() for future in futures]

    output = {
        "url": args.url,
        "returned_count_per_request": first["count"],
        "sequential": summarize(sequential),
        "concurrent": summarize(parallel),
        "gate1_reference_targets_ms": {
            "sequential_response_under_100ms": "compare with max_ms",
            "50_concurrent_responses_under_250ms": "compare with max_ms",
        },
        "measurement_note": "Record dataset size and machine/service conditions with these timings.",
    }
    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    main()
