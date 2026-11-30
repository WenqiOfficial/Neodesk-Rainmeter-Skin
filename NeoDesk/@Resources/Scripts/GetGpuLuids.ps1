$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Runtime.InteropServices;

public static class NeoDeskGpuDetection
{
    private const uint SoftwareOrRemote = 3; // DXGI_ADAPTER_FLAG
    private const uint AdapterAddress = 6; // KMTQAITYPE_ADAPTERADDRESS
    private const uint AdapterType = 15; // KMTQAITYPE_ADAPTERTYPE
    private const uint PhysicalAdapterCount = 30; // KMTQAITYPE_PHYSICALADAPTERCOUNT
    private const uint PhysicalAdapterPnpKey = 41; // KMTQAITYPE_PHYSICALADAPTERPNPKEY
    private const int RenderSupported = 1;
    private const int NonPhysicalAdapter = (1 << 2) | (1 << 6) | (1 << 7); // Software, indirect, paravirtualized
    private const int AdapterNotFound = unchecked((int)0x887a0002);

    public sealed class Adapter
    {
        public string Luid;
        public string Name;
        public string PnpInstanceId;
        public int PciAddress;
        public uint VendorId;
        public uint EnumerationIndex;
        public uint PhysicalIndex;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Luid
    {
        public uint Low;
        public int High;

        public override string ToString()
        {
            return string.Format(CultureInfo.InvariantCulture, "0x{0:x8}_0x{1:x8}", unchecked((uint)High), Low);
        }
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct AdapterDescription // DXGI_ADAPTER_DESC1
    {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
        public string Description;
        public uint VendorId, DeviceId, SubSystemId, Revision;
        public UIntPtr DedicatedVideoMemory, DedicatedSystemMemory, SharedSystemMemory;
        public Luid AdapterLuid;
        public uint Flags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct OpenAdapter
    {
        public Luid AdapterLuid;
        public uint Handle;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct QueryAdapter
    {
        public uint Handle, Type;
        public IntPtr Data;
        public uint Size;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct QueryPnpKey
    {
        public uint PhysicalIndex, KeyType;
        public IntPtr Path, PathLength;
    }

    [DllImport("dxgi.dll", ExactSpelling = true)]
    private static extern int CreateDXGIFactory1(ref Guid iid, out IntPtr factory);

    [DllImport("gdi32.dll", ExactSpelling = true)]
    private static extern int D3DKMTOpenAdapterFromLuid(ref OpenAdapter request);

    [DllImport("gdi32.dll", ExactSpelling = true)]
    private static extern int D3DKMTQueryAdapterInfo(ref QueryAdapter request);

    [DllImport("gdi32.dll", ExactSpelling = true)]
    private static extern int D3DKMTCloseAdapter(ref uint handle);

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    private delegate int EnumAdapters1(IntPtr factory, uint index, out IntPtr adapter);

    [UnmanagedFunctionPointer(CallingConvention.StdCall)]
    private delegate int GetDesc1(IntPtr adapter, out AdapterDescription description);

    private static IntPtr GetMethod(IntPtr instance, int index)
    {
        return Marshal.ReadIntPtr(Marshal.ReadIntPtr(instance), index * IntPtr.Size);
    }

    private static int GetPciAddress(ref QueryAdapter query)
    {
        query.Type = AdapterAddress;
        query.Size = 3 * sizeof(uint);
        if (D3DKMTQueryAdapterInfo(ref query) != 0)
            return int.MaxValue;

        int bus = Marshal.ReadInt32(query.Data, 0);
        int device = Marshal.ReadInt32(query.Data, 4);
        int function = Marshal.ReadInt32(query.Data, 8);
        // Some adapters return a sentinel PCI address even when the query succeeds.
        return (uint)bus <= 255 && (uint)device <= 31 && (uint)function <= 7
            ? (bus << 8) | (device << 3) | function
            : int.MaxValue;
    }

    private static string GetPnpInstanceId(uint handle, uint physicalIndex)
    {
        const int capacity = 512;
        const string enumPrefix = "\\Enum\\";
        int requestSize = Marshal.SizeOf(typeof(QueryPnpKey));
        IntPtr buffer = Marshal.AllocHGlobal(requestSize + sizeof(uint) + capacity * sizeof(char));
        try
        {
            var key = new QueryPnpKey
            {
                PhysicalIndex = physicalIndex,
                KeyType = 1, // D3DKMT_PNP_KEY_HARDWARE
                PathLength = IntPtr.Add(buffer, requestSize),
                Path = IntPtr.Add(buffer, requestSize + sizeof(uint))
            };
            Marshal.WriteInt32(key.PathLength, capacity);
            Marshal.StructureToPtr(key, buffer, false);
            var query = new QueryAdapter { Handle = handle, Type = PhysicalAdapterPnpKey, Data = buffer, Size = (uint)requestSize };
            if (D3DKMTQueryAdapterInfo(ref query) != 0)
                return null;

            int length = Marshal.ReadInt32(key.PathLength);
            if (length < 2 || length > capacity)
                return null;
            string path = Marshal.PtrToStringUni(key.Path, length - 1);
            int start = path.IndexOf(enumPrefix, StringComparison.OrdinalIgnoreCase);
            return start < 0 ? null : path.Substring(start + enumPrefix.Length);
        }
        finally
        {
            Marshal.FreeHGlobal(buffer);
        }
    }

    private static void AddPhysicalAdapters(List<Adapter> adapters, AdapterDescription description, uint index)
    {
        var open = new OpenAdapter { AdapterLuid = description.AdapterLuid };
        if (D3DKMTOpenAdapterFromLuid(ref open) != 0)
            return;

        IntPtr data = IntPtr.Zero;
        try
        {
            data = Marshal.AllocHGlobal(3 * sizeof(uint));
            var query = new QueryAdapter { Handle = open.Handle, Data = data, Type = AdapterType, Size = sizeof(uint) };
            bool hasAdapterType = D3DKMTQueryAdapterInfo(ref query) == 0;
            int flags = hasAdapterType ? Marshal.ReadInt32(data) : 0;
            if (hasAdapterType && ((flags & NonPhysicalAdapter) != 0 || (flags & RenderSupported) == 0))
                return;

            int pciAddress = GetPciAddress(ref query);
            if (!hasAdapterType && pciAddress == int.MaxValue)
                return;

            query.Type = PhysicalAdapterCount;
            query.Size = sizeof(uint);
            int count = D3DKMTQueryAdapterInfo(ref query) == 0 ? Math.Max(1, Marshal.ReadInt32(data)) : 1;
            for (uint physicalIndex = 0; physicalIndex < count; physicalIndex++)
            {
                adapters.Add(new Adapter
                {
                    Luid = description.AdapterLuid.ToString(),
                    Name = description.Description,
                    PciAddress = physicalIndex == 0 ? pciAddress : int.MaxValue,
                    VendorId = description.VendorId,
                    EnumerationIndex = index,
                    PhysicalIndex = physicalIndex,
                    PnpInstanceId = count > 1 ? GetPnpInstanceId(open.Handle, physicalIndex) : null
                });
            }
        }
        finally
        {
            Marshal.FreeHGlobal(data);
            D3DKMTCloseAdapter(ref open.Handle);
        }
    }

    public static List<Adapter> Detect()
    {
        var factoryId = new Guid("770aae78-f26f-4dba-a829-253c83d1b387"); // IDXGIFactory1
        IntPtr factory;
        Marshal.ThrowExceptionForHR(CreateDXGIFactory1(ref factoryId, out factory));

        var adapters = new List<Adapter>();
        try
        {
            // Vtable slots for IDXGIFactory1::EnumAdapters1 and IDXGIAdapter1::GetDesc1.
            const int enumAdapters1Slot = 12;
            const int getDesc1Slot = 10;
            var enumerate = Marshal.GetDelegateForFunctionPointer<EnumAdapters1>(GetMethod(factory, enumAdapters1Slot));
            for (uint index = 0; ; index++)
            {
                IntPtr adapter;
                int result = enumerate(factory, index, out adapter);
                if (result == AdapterNotFound)
                    break;
                Marshal.ThrowExceptionForHR(result);

                try
                {
                    var getDescription = Marshal.GetDelegateForFunctionPointer<GetDesc1>(GetMethod(adapter, getDesc1Slot));
                    AdapterDescription description;
                    if (getDescription(adapter, out description) >= 0 && (description.Flags & SoftwareOrRemote) == 0)
                        AddPhysicalAdapters(adapters, description, index);
                }
                finally
                {
                    Marshal.Release(adapter);
                }
            }
        }
        finally
        {
            Marshal.Release(factory);
        }

        return adapters;
    }
}
'@

$adapters = [NeoDeskGpuDetection]::Detect()
foreach ($adapter in $adapters) {
    if (-not $adapter.PnpInstanceId -or -not (Get-Command Get-PnpDeviceProperty -ErrorAction SilentlyContinue)) { continue }

    # A linked adapter has multiple physical devices under one LUID.
    $deviceProperties = @{}
    Get-PnpDeviceProperty -InstanceId $adapter.PnpInstanceId -KeyName @(
        'DEVPKEY_Device_FriendlyName', 'DEVPKEY_Device_DeviceDesc',
        'DEVPKEY_Device_BusNumber', 'DEVPKEY_Device_Address'
    ) -ErrorAction SilentlyContinue | ForEach-Object { $deviceProperties[$_.KeyName] = $_.Data }

    $name = $deviceProperties['DEVPKEY_Device_FriendlyName']
    if (-not $name) { $name = $deviceProperties['DEVPKEY_Device_DeviceDesc'] }
    if ($name) { $adapter.Name = $name }

    $bus = $deviceProperties['DEVPKEY_Device_BusNumber']
    $address = $deviceProperties['DEVPKEY_Device_Address']
    if ($null -ne $bus -and $null -ne $address -and $bus -ge 0 -and $bus -le 255 -and ($address -shr 16) -le 31 -and ($address -band 65535) -le 7) {
        $adapter.PciAddress = ($bus -shl 8) -bor (($address -shr 16) -shl 3) -bor ($address -band 65535)
    }
}

$ordered = $adapters | Sort-Object -Property PciAddress, EnumerationIndex, PhysicalIndex
$rows = foreach ($adapter in $ordered) {
    $name = ([string]$adapter.Name -replace '[\x00-\x1f\x7f-\x9f]', ' ').Trim()
    '{0}|{1}|{2:x}|{3}' -f $adapter.Luid, $adapter.PhysicalIndex, $adapter.VendorId, $name
}

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::WriteLine('NeoDeskGpuAdapters:2')
foreach ($row in $rows) { [Console]::WriteLine($row) }
