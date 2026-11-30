# GPU metrics

NeoDesk uses the built-in Rainmeter `UsageMonitor` plugin and the Windows `GPU Engine` performance counter.

## Sample format

```text
pid_42164_luid_0x00000000_0x00015568_phys_0_eng_0_engtype_3D
pid_42164_luid_0x00000000_0x00015568_phys_0_eng_3_engtype_Copy
```

Each sample is already split by process ID and engine instance.

## Aggregation

`GpuSplit.lua` sums process samples that share the same adapter LUID, physical adapter index, and engine number. Each GPU shows its busiest sampled engine, capped at 100%. The skin reads the 32 highest-valued UsageMonitor instances each second. A GPU with no instance in that sample set displays 0%. [Rainmeter UsageMonitor](https://docs.rainmeter.net/manual/plugins/usagemonitor/)

## Display

The GPU names share one line, separated by ` & `. The percentages share another line, separated by `/`. Long names are shortened at the end, with full names available in the tooltip.

The shared bar uses the same order and colors each segment by the adapter's brand. When the percentages add up to more than 100%, the segments are scaled proportionally to fit the track.

## Adapter identification

When the System skin loads or refreshes, Rainmeter's built-in `RunCommand` runs `GetGpuLuids.ps1` once. The script enumerates hardware render adapters through DXGI and D3DKMT and passes their current LUIDs and physical adapter indexes to `GpuSplit.lua`. The skin uses the device names reported by Windows.

The display order follows Windows Task Manager's PCI bus, device, and function order. Adapters without a reported PCI address follow in DXGI enumeration order. [Windows Task Manager GPU ordering](https://devblogs.microsoft.com/directx/gpus-in-the-task-manager/)
