```

BenchmarkDotNet v0.14.0, Fedora Linux 42 (Container Image)
Intel Xeon Gold 6133 CPU 2.50GHz, 2 CPU, 80 logical and 40 physical cores
.NET SDK 8.0.428
  [Host]     : .NET 8.0.34 (8.0.3426.52217), X64 RyuJIT AVX-512F+CD+BW+DQ+VL
  DefaultJob : .NET 8.0.34 (8.0.3426.52217), X64 RyuJIT AVX-512F+CD+BW+DQ+VL


```
| Method               | Size   | Mean        | Error     | StdDev     | Median      | Ratio | RatioSD | Gen0    | Allocated | Alloc Ratio |
|--------------------- |------- |------------:|----------:|-----------:|------------:|------:|--------:|--------:|----------:|------------:|
| **ParseOnly**            | **large**  |   **900.66 μs** |  **8.533 μs** |   **7.981 μs** |   **900.23 μs** |  **1.00** |    **0.01** |  **1.9531** |   **41833 B** |        **1.00** |
| ParseAnalyzeEvaluate | large  | 1,906.75 μs | 49.014 μs | 131.672 μs | 1,866.99 μs |  2.12 |    0.15 | 11.7188 |  177102 B |        4.23 |
| Fingerprint          | large  |   831.30 μs | 83.356 μs | 232.364 μs |   720.88 μs |  0.92 |    0.26 |       - |    4489 B |        0.11 |
|                      |        |             |           |            |             |       |         |         |           |             |
| **ParseOnly**            | **median** |    **97.68 μs** |  **3.627 μs** |  **10.465 μs** |    **92.83 μs** |  **1.01** |    **0.15** |  **0.2441** |    **4410 B** |        **1.00** |
| ParseAnalyzeEvaluate | median |   184.71 μs |  3.667 μs |   5.816 μs |   185.25 μs |  1.91 |    0.20 |  1.2207 |   19652 B |        4.46 |
| Fingerprint          | median |    70.26 μs |  1.392 μs |   3.763 μs |    70.95 μs |  0.73 |    0.08 |       - |     648 B |        0.15 |
|                      |        |             |           |            |             |       |         |         |           |             |
| **ParseOnly**            | **small**  |    **60.36 μs** |  **0.982 μs** |   **1.008 μs** |    **60.48 μs** |  **1.00** |    **0.02** |  **0.1831** |    **2896 B** |        **1.00** |
| ParseAnalyzeEvaluate | small  |   136.14 μs |  2.696 μs |   4.035 μs |   136.72 μs |  2.26 |    0.08 |  0.9766 |   15970 B |        5.51 |
| Fingerprint          | small  |    39.62 μs |  0.559 μs |   0.523 μs |    39.67 μs |  0.66 |    0.01 |       - |     472 B |        0.16 |
