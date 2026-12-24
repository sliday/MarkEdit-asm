# Speed: blood against asm

Load average 22 before, 10 after (16 cores). 15 interleaved rounds. Ratio = blood time / asm time; under 1 means blood is faster. Median [bootstrap 95%].

**Geometric mean over commands: 1.033**

| Command | Size | blood median (min) | asm median (min) | Ratio | JS original |
|---|---|---|---|---|---|
| tokens | 100 KB | 93.5 us (92.2 us) | 67.5 us (66.9 us) | 1.383 [1.370, 1.387] | 7.81 ms |
| toc | 100 KB | 42.6 us (42.2 us) | 41.1 us (40.7 us) | 1.036 [1.032, 1.044] | 7.59 ms |
| eol detect | 100 KB | 1.6 us (1.6 us) | 3.1 us (3.1 us) | 0.527 [0.520, 0.533] |  |
| eol lf | 100 KB | 1.6 us (1.6 us) | 1.1 us (1.0 us) | 1.556 [1.500, 1.560] |  |
| eol crlf | 100 KB | 6.8 us (6.7 us) | 4.7 us (4.6 us) | 1.434 [1.425, 1.439] |  |
| find | 100 KB | 4.6 us (4.5 us) | 4.2 us (4.2 us) | 1.088 [1.079, 1.089] |  |
| fuzzy | 100 KB | 41.7 us (41.0 us) | 39.2 us (38.5 us) | 1.062 [1.056, 1.079] |  |
| fmt bold | 100 KB | 1.8 us (1.7 us) | 1.8 us (1.8 us) | 0.955 [0.953, 0.977] |  |
| fmt h2 | 100 KB | 1.8 us (1.7 us) | 1.8 us (1.8 us) | 0.976 [0.932, 0.977] |  |
| fmt bullet | 100 KB | 1.8 us (1.7 us) | 1.8 us (1.8 us) | 0.977 [0.955, 1.023] |  |
| tokens | 1 MB | 1.16 ms (1.12 ms) | 970.2 us (921.7 us) | 1.191 [1.180, 1.197] | 91.40 ms |
| toc | 1 MB | 517.3 us (502.6 us) | 560.0 us (540.9 us) | 0.928 [0.916, 0.949] | 87.52 ms |
| eol detect | 1 MB | 18.8 us (18.6 us) | 30.8 us (30.4 us) | 0.608 [0.606, 0.611] |  |
| eol lf | 1 MB | 21.2 us (21.0 us) | 12.3 us (12.0 us) | 1.724 [1.698, 1.758] |  |
| eol crlf | 1 MB | 71.6 us (69.7 us) | 45.7 us (45.0 us) | 1.552 [1.488, 1.568] |  |
| find | 1 MB | 47.3 us (46.2 us) | 44.0 us (43.2 us) | 1.065 [1.046, 1.086] |  |
| fuzzy | 1 MB | 718.0 us (687.0 us) | 846.7 us (807.7 us) | 0.859 [0.841, 0.869] |  |
| fmt bold | 1 MB | 23.5 us (21.5 us) | 24.7 us (22.2 us) | 0.962 [0.935, 0.995] |  |
| fmt h2 | 1 MB | 24.4 us (23.0 us) | 24.1 us (21.9 us) | 1.012 [1.000, 1.021] |  |
| fmt bullet | 1 MB | 24.0 us (21.9 us) | 23.2 us (21.9 us) | 1.013 [0.987, 1.047] |  |
| tokens | 10 MB | 13.10 ms (12.66 ms) | 11.02 ms (10.78 ms) | 1.175 [1.168, 1.184] | 891.54 ms |
| toc | 10 MB | 6.22 ms (5.95 ms) | 7.00 ms (6.61 ms) | 0.897 [0.893, 0.911] | 836.89 ms |
| eol detect | 10 MB | 216.6 us (208.9 us) | 346.7 us (343.0 us) | 0.625 [0.620, 0.626] |  |
| eol lf | 10 MB | 228.4 us (224.8 us) | 130.0 us (127.6 us) | 1.734 [1.709, 1.771] |  |
| eol crlf | 10 MB | 1.64 ms (1.54 ms) | 1.46 ms (1.40 ms) | 1.119 [1.093, 1.137] |  |
| find | 10 MB | 574.2 us (561.6 us) | 708.6 us (672.7 us) | 0.816 [0.803, 0.828] |  |
| fuzzy | 10 MB | 9.14 ms (8.95 ms) | 10.34 ms (10.17 ms) | 0.884 [0.878, 0.890] |  |
| fmt bold | 10 MB | 249.4 us (238.6 us) | 249.2 us (237.0 us) | 0.999 [0.984, 1.008] |  |
| fmt h2 | 10 MB | 250.5 us (238.8 us) | 250.6 us (246.1 us) | 1.000 [0.996, 1.001] |  |
| fmt bullet | 10 MB | 249.8 us (244.8 us) | 250.2 us (248.1 us) | 1.003 [0.995, 1.005] |  |

JS parse only, no output text: 100 KB 7.03 ms, 1 MB 81.75 ms, 10 MB 778.62 ms

| | blood | asm |
|---|---|---|
| Process start, empty file | 5.22 ms (min 4.65) | 4.09 ms (min 3.49) |
| Peak memory, tokens 100 KB | 9.6 MB | 6.3 MB |
| Peak memory, tokens 1 MB | 14.3 MB | 9.3 MB |
| Peak memory, tokens 10 MB | 65.4 MB | 40.7 MB |
| Binary size | 1,802,242 bytes | 142,944 bytes |
