"""Inspect this project's unsigned, thin arm64 iPhone build without executing it."""
import hashlib
import plistlib
import struct
import sys
import zipfile
from pathlib import Path, PurePosixPath


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify(path):
    prefix = "Payload/SwiftUIPocket.app/"
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        require(len(names) == len(set(names)), "Duplicate paths")
        require(sum(e.file_size for e in archive.infolist()) <= 128 * 1024**2, "Oversized sample")
        for name in names:
            require(name == "Payload/" or name.startswith(prefix), "Unexpected payload path")
            require(".." not in PurePosixPath(name).parts and "\\" not in name, "Bad path")
            require("_CodeSignature" not in name and not name.endswith("embedded.mobileprovision"),
                    "Signature or provisioning profile found")
        require(archive.testzip() is None, "Bad ZIP checksum")
        info = plistlib.loads(archive.read(prefix + "Info.plist"))
        require(info["CFBundleIdentifier"] == "dev.swiftuipocket.tinywins", "Wrong bundle ID")
        require(info["CFBundlePackageType"] == "APPL", "Not an application")
        require(info["CFBundleSupportedPlatforms"] == ["iPhoneOS"], "Not a device app")
        require(info["CFBundleExecutable"] == "SwiftUIPocket", "Wrong executable")
        entry = archive.getinfo(prefix + info["CFBundleExecutable"])
        require((entry.external_attr >> 16) & 0o111, "Not executable")
        binary = archive.read(entry)

    magic, cpu, _, kind, count, size, _, _ = struct.unpack_from("<8I", binary)
    require((magic, cpu, kind) == (0xfeedfacf, 0x100000c, 2), "Not a thin arm64 executable")
    end = 32 + size
    require(end <= len(binary), "Truncated load commands")
    off, found = 32, False
    for _ in range(count):
        cmd, n = struct.unpack_from("<II", binary, off)
        require(n >= 8 and off + n <= end, "Invalid load command")
        require(cmd != 0x1d, "LC_CODE_SIGNATURE present")
        if cmd == 0x32:
            require(n >= 24 and struct.unpack_from("<I", binary, off + 8)[0] == 2,
                    "Invalid build platform (expected iOS, not simulator)")
            found = True
        off += n
    require(off == end and found, "Missing or malformed build version")
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    print("PASS / unsigned arm64 iPhoneOS / minimum iOS", info["MinimumOSVersion"])
    print("\nSHA256:", digest)


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
