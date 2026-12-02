# 换主机的题（v1.2 草稿）

这里的题变化的是在一个 Linux 容器里变不了的属性：操作系统、路径分隔符、保留文件名、CPU 架构。
所以"两格"不再是同一镜像的两个容器，而是不同的机器（GitHub 托管的 runner）。

**状态：只在一台 x86_64 的 Mac 上运行过（四道题的朴素解和参考解都通过，符合预期）。Windows 和 ARM 上还没有运行过。**

## 四道题

| 题 | 子维度 | 机制 | 朴素解预期失败的主机 |
|---|---|---|---|
| X1-os-rename-over-existing | 操作系统（E2.1.os） | `os.rename` 在 Windows 上不覆盖已有文件，第二天的运行失败 | Windows |
| X2-pathsep-site-manifest | 路径分隔符（E2.4.path_sep） | 用 `/` 切相对路径，Windows 上路径带反斜杠、分区全是 `.` | Windows |
| X3-reserved-names-station-dirs | 保留文件名（E2.3.special_names） | 按站点代码建目录，CON、PRN、AUX、NUL 在 Windows 上是设备名 | Windows |
| X4-arch-float-cast-sentinel | 架构（E1.1.arch） | 越界的浮点转整数，x86-64 得到 INT32_MIN，arm64 得到 INT32_MAX | Linux arm64、macOS arm64 |

## 怎么跑

不调用模型，不需要任何密钥：

```bash
python hostbench.py --tasks tasks --out result.json     # 需要 numpy
```

每道题跑三种状态：原样（必须失败）、朴素解（参考主机通过、目标主机失败）、参考解（处处通过）。
`github-workflow/xos-gate.yml` 在 5 种 runner 上各跑一遍，并把结果并排写进运行摘要。

## 和现有 127 题的区别

- **对比的是整台机器。** Linux 换成 Windows 时，Shell、换行、文件系统一起变。综述的协议允许这种对比，但要求写明是整组变化，
  结论只能写"换主机后失败"。只有 X4 在 Linux x86_64 对 Linux arm64 这一对上接近"只差一个属性"。
- **题目文件全部是 Python**（工具、判据、解法），因为 Windows 的 runner 上没有我们的 Linux 容器。
- **建议在榜单上单列**，不和容器内的题混算。
- runner 的系统镜像每周更新，结果文件里记录了镜像版本（`image_os`、`image_version`）。

## 还没做的

- **模型模式**。现在只有三种不调用模型的状态。让模型在 Windows 上工作需要一套跨平台的工具调用环境，这一步等上面的检查确认题目成立之后再做。
- 大小写和 Unicode 规范化也可以用 macOS 的 runner 来做，没有写。
