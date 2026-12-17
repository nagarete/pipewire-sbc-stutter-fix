# pipewire-sbc-stutter-fix

A patch for PipeWire's SBC codec. It fixes a Bluetooth speaker that plays well at first, then starts to stutter every few seconds and does not recover until the stream restarts.

This is an unofficial fix, not part of PipeWire. I tested it with one speaker (ACOME A5) and one USB adapter (Realtek RTL8761BU, `0bda:8771`) on PipeWire 1.6.12.

## Do you have this problem?

While the speaker is stuttering, restart the stream:

```sh
pactl suspend-sink @DEFAULT_SINK@ 1; pactl suspend-sink @DEFAULT_SINK@ 0
```

If the stutter stops and comes back later, look at the bitpool, which is the SBC quality level. This runs WirePlumber in the terminal, so the sound cuts out for a moment:

```sh
systemctl --user stop wireplumber
WIREPLUMBER_DEBUG="2,spa.bluez5.sink*:4" wireplumber 2>&1 | grep bitpool
```

Play something. With this problem the level climbs to the same number, drops by 2 and repeats:

```
increase bitpool: 48
increase bitpool: 49
reduce bitpool: 47
increase bitpool: 48
increase bitpool: 49
reduce bitpool: 47
```

Press Ctrl+C, then run `systemctl --user start wireplumber`.

The fix only helps with the SBC codec. `pactl list sinks | grep codec` shows which one you use.

## Install

You need WirePlumber as a systemd user service, plus `gcc`, `curl`, `patch`, `pkg-config` and the development files for PipeWire, SBC and BlueZ. On Arch the `pipewire`, `sbc` and `bluez-libs` packages include those files.

```sh
git clone https://github.com/nagarete/pipewire-sbc-stutter-fix
cd pipewire-sbc-stutter-fix
./install.sh
```

The script downloads the codec source for your PipeWire version from PipeWire's GitLab, patches it and builds it. It installs to `~/.local/lib/pipewire-sbc-stutter-fix` and does not need root.

**Run `./install.sh` again after every PipeWire update.** Until you do, WirePlumber uses the stock codec. Sound keeps working, but the stutter can return.

To remove it, run `./uninstall.sh`.

## Cause

PipeWire puts as many SBC frames in a packet as the negotiated MTU allows. The MTU here is 716 bytes. A 2-DH5 radio packet holds 679 bytes.

| Bitpool | Stock frames | Stock size | Patched frames | Patched size |
|---|---|---|---|---|
| 48 | 6 | 671 | 6 | 671 |
| 49 | 6 | **683** | 5 | 572 |
| 50 | 6 | **695** | 5 | 582 |
| 51 | 6 | **707** | 5 | 592 |
| 52 | 6 | **719** | 5 | 602 |
| 53 | 5 | 612 | 5 | 612 |

Sizes are calculated and include the 4-byte L2CAP header. Bold sizes do not fit in one 2-DH5 packet.

The speaker starts at 53 and plays well. After a short stall PipeWire lowers the bitpool, then raises it by 1 at a time. At 49 the packets are too big, the speaker stalls again and the bitpool drops to 47. It never gets back to 53.

The patch limits the packet to 675 bytes plus the L2CAP header. PipeWire can still lower the quality on a weak signal.

I did not capture the radio traffic. The link between packet size and stalls comes from the sizes and the test results below.

## Test results

Each run is 60 seconds. A stall is a gap of more than 60 ms between packets sent to the adapter.

| Test | Stock | Patched |
|---|---|---|
| Bitpool fixed at 49 | 508, 514 | 0 |
| Bitpool fixed at 50 | 438, 465 | 0 |
| Start at 47 and let PipeWire adjust it | 30 | 1, 0 |

The logs and the script that counts the stalls are in [tests](tests/README.md).

In the last test the stock codec kept repeating 47, 48, 49. The patched codec reached 53 and stayed there.

## Limits

- A device that uses 3-DH5 packets can take more than 679 bytes. The patch works there too, but sends more, smaller packets than needed.
- Other PipeWire versions are untested. If the patch does not fit, the build stops and changes nothing.

## Credits

Claude, an AI model by Anthropic, found the cause, wrote the patch and scripts, and ran the tests on my PC.

The codec is PipeWire's, by Wim Taymans and contributors. MIT license, see [LICENSE](LICENSE).
