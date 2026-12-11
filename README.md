# Android partition backup (userdata excluded)

Small scripts to back up every `/dev/block/by-name` partition except
`userdata`, `cache`, and raw `sd*` entries.

The scripts are written for a rooted Android shell (`su`) and can be used on
devices such as the OnePlus 16.

## What it does

```text
1. backup.sh
   - reads every symlink in /dev/block/by-name
   - skips userdata*, cache*, sd*
   - writes each partition with dd bs=4M conv=fsync
   - syncs and writes SHA256SUMS

2. verify.sh
   - runs sha256sum -c SHA256SUMS on the device

3. pull.ps1 (Windows PC)
   - pulls /sdcard/backup_img to the PC
   - verifies SHA256SUMS locally

4. pull.sh (Linux/macOS PC)
   - same as pull.ps1
```

## Warning

```text
/sdcard is stored on userdata.
The backup therefore lives inside userdata until you pull it.
Always copy it to a PC before wiping or formatting data.
```

```text
Some partitions are mounted while Android is running.
A backup taken from Android is a snapshot, not a crash-consistent image.
A recovery-based backup is preferred when possible.
```

```text
This does not include userdata.
It does not replace a full firmware restore.
No EDL fallback is assumed.
```

## Device usage

```sh
adb shell
su
sh /data/local/tmp/backup.sh
```

If the scripts are on the PC:

```sh
adb push backup.sh /data/local/tmp/backup.sh
adb push verify.sh /data/local/tmp/verify.sh
adb shell su -c 'sh /data/local/tmp/backup.sh'
adb shell su -c 'sh /data/local/tmp/verify.sh'
```

The default destination is:

```text
/sdcard/backup_img
```

You can pass another directory:

```sh
sh backup.sh /sdcard/my_backup
```

## PC copy

Windows:

```powershell
.\pull.ps1
```

Linux/macOS:

```sh
./pull.sh
```

## Notes

- `userdata` is deliberately excluded.
- `cache` is excluded.
- Raw `sd*` entries are excluded.
- `persist`, `keymaster`, `oplusreserve1`, `misc`, and `frp` are included
  because they contain device state.
- Check free space before starting. A full dump can be large.
