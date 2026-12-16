# mbgku

TWRP itel S25 (S685LN): [run the vendor_boot build](https://github.com/ganendra4u/mbgku/actions/workflows/build-twrp.yml).

The workflow uses TWRP `twrp-12.1`, lunch target `twrp_S685LN-eng`, and
`vendorbootimage`. Device tree:
[ganendra4u/android_device_itel_S685LN, branch recovery](https://github.com/ganendra4u/android_device_itel_S685LN/tree/recovery).

```sh
gh workflow run build-twrp.yml --repo ganendra4u/mbgku -f device_ref=recovery
```

A successful run uploads `vendor_boot.img`, SHA256, validation results, and the
device tree commit. Build logs and the pinned source manifest are uploaded even
on failure. Validation checks the stock 100 MiB v4 image layout, DTB, kernel
modules, and TWRP payload. Hardware boot and Android 15 data decryption still
require device testing; decryption is disabled in the initial device tree.
