# Test logs

All logs are from Dec 17 2026, on one PC with the ACOME A5 speaker and the RTL8761BU adapter. I removed user names, app names and full device addresses, and kept only the relevant lines of the PipeWire debug log.

| File | What it shows |
|---|---|
| [stock-long-run.log](stock-long-run.log) | The unmodified codec playing for 30 minutes, one line per 10 seconds. It had 16 stalls in the first 1490 seconds, then got stuck at about 16:14:50. I restarted the stream at 16:16:54 and the stalls stopped. From 16:18:36 on I was already testing other builds, so ignore those lines. |
| [stock-fixed-levels.log](stock-fixed-levels.log) | The stock packet size with the bitpool fixed at 48, 49 and 50. The first run at 48 includes a long pause that I can't explain. |
| [stock-start-47-bitpool.log](stock-start-47-bitpool.log) | PipeWire's debug log with the stock codec started at 47. The level repeats 47, 48, 49. |
| [stock-start-47-stalls.log](stock-start-47-stalls.log) | The stalls during that same run, 41 in 75 seconds. |
| [patched-vs-stock.log](patched-vs-stock.log) | The patch at fixed levels 49 and 50, then the patch and the stock codec both started at 47. |
| [firmware.log](firmware.log) | Four adapter firmware versions with the stock codec. The stalls did not follow the firmware. Three of the versions are from linux-firmware and one is from the Windows driver. |

[gaps.py](gaps.py) counts the stalls. It reads the adapter's counter of sent packets every 2 ms and reports gaps of more than 60 ms.

```sh
python3 tests/gaps.py 60
```

Some logs have `expected` and `missing` values. Ignore them. They assume 62.5 packets per second, which is only right for 6 frames per packet. I removed them from the script.
