# polaris CI 骨架 —— arm64 iPadOS 17.7.11 内核基线（GitHub Actions · macos-26）

> 目标机：小米 MIX 2S（`polaris`，SDM845 / Adreno 630，6+128 GB，BL 已解锁）。
> 路线（R19）：先跑通 arm64 iPadOS 17.7.11 基线（xnu-10063.141.1，无 SW-PAC），再迁 arm64e + SW-PAC + macOS 27。
> 本目录是**可直接 `git init` + push 的最小仓库骨架**；本轮未 push、未登录 GitHub、未触碰手机。

## 1. 目录结构

```
repo-skeleton/
├── .github/workflows/kernel-baseline.yml   # CI：macos-26，只编内核，上传 Mach-O 产物
├── board.toml                              # 板级描述（占位，结构照 7HE pipa 仓）
├── configs/polaris_ipados17_defconfig      # arm64 基线内核配置（占位，驱动 archive 已注释）
├── socs/sdm845/soc.toml                    # SDM845 SoC profile（占位）
├── socs/sdm845/configs/sdm845.config     # 共享 SDM845 内核片段
├── dts/polaris.dts                         # 设备树占位（草稿在 M0-骨架/，接线时拷入）
├── scripts/
│   ├── select-xcode.sh                     # 选 Xcode 26.6 + 装 Homebrew 工具 + 探针
│   └── push-and-trigger.sh                 # 一键 init/push/触发脚本（**未执行**）
├── .gitignore / .gitattributes             # 照 7HE 仓：二进制/固件/产物一律不入库
└── README.md
```

## 2. 已核实的构建事实（取自 7HE 参照仓，非推测）

参照：`工作区/repos/pipa-macos27-7he/.github/workflows/macos-build.yml`、`repos/UniXNU/scripts/unixnu/kernel.py`、`core-upstream/docs/building.md`。

| 项 | 事实 |
| --- | --- |
| Runner | `macos-26`（Apple Silicon），`timeout-minutes: 360`（6 h 硬顶）；规格 3 vCPU / 7 GB / 14 GB SSD |
| Xcode | 默认 `/Applications/Xcode_26.6.app`；镜像另预装 26.5 / 26.4.1 / 26.3 / 26.2 / 26.1.1 / 26.0.1；`DEVELOPER_DIR` 指过去即可，无需 `xcode-select` |
| 主机工具 | Python 3.13；`brew install llvm lld mtools dtc`，按需 `unifdef`、`lzfse` |
| 源码 | UniXNU 上游浅克隆并钉 `UNIXNU_COMMIT=d87c345…`（同 7HE ci.yml）；`unixnu fetch` 拉 Apple OSS 引用与子模块 |
| 入口命令链 | `defconfig` → `status` → `fetch` → `ipsw info` → `ipsw fetch` → `tree` → `build kernel` |
| 内核步骤 | `./unixnu build kernel -D <device> --out <out> --os 17`；内核步骤**含 prelink**（cli.py：kernel 步调 `kernel.prelink`） |
| 产物 | `$WORK_DIR/kernel/kernel.macho`（+ 记录 `kernel.macho.json`；失败留 `.failed.json`）；`WORK_DIR` 默认 `out/<device>/<os_profile>/<config>` |
| 上传 | `actions/upload-artifact@v4`，保留 14 天；只传 Mach-O + 日志，不传镜像/固件 |
| Action 版本 | `actions/checkout@v4`、`actions/setup-python@v5`、`actions/upload-artifact@v4`（均为 7HE 仓已用版本） |
| Secrets | **纯内核步骤不需要任何 secret**；`UNIXNU_UNIQUE_CHIP_ID` 只在 payload 步骤用（本骨架未含）；私有设备仓才需 `UNIXNU_DEVICE_TOKEN`（本仓自检出仓，不需要） |
| 基线 profile | `ipados-17.7.11-21H461`，arm64，xnu-10063.141.1 / Darwin 23.6.0，页大小 4096，无 SW-PAC |

## 3. 落地步骤（用户操作）

1. **建仓**：GitHub 账号下新建**空仓库**（不要勾 README / license / .gitignore）。**公开仓**首选——标准 runner 公开仓免费、不限 Actions 分钟数；私有仓 Free 额度约 193 macOS 分钟/月（$0.062/min）。
2. **开 Actions**：仓库 Settings → Actions → General → Allow all actions（首次 push 出 workflow 文件后，Actions 标签才出现）。
3. **本地推送**（二选一）：
   - 一键：`GH_OWNER=<账号> GH_REPO=<仓名> bash scripts/push-and-trigger.sh`（脚本内命令均未执行；需要本机 `gh` 已 `gh auth login`，或配好 HTTPS/SSH 凭据）。
   - 手动：在本目录 `git init -b main && git add . && git commit -m "..."`，加 remote 后 `git push -u origin main`。
4. **触发**：Actions → `polaris Kernel Baseline` → Run workflow；或 `gh workflow run kernel-baseline.yml -R <owner>/<repo>`。产物在 run 页 Artifacts 下载。

> 权限口径：push 到分支需要该仓的写权限（自己的仓默认有）；fork 仓首次跑 Actions 可能需要仓管理员在 Actions 页批准 workflow 运行。

## 4. 还差什么才能真的跑

### 4.1 用户侧（不给这些 CI 起不来）

- [ ] GitHub 账号 + 一个公开仓（或接受私有仓额度）+ Actions 已开启。
- [ ] 本机 git 身份已配置；`gh` 已登录或推送凭据就绪（**本轮不代登、不代推**）。
- [ ] 网络：runner 需能访问 GitHub、Apple OSS 公开 git 源、Apple IPSW CDN。

### 4.2 板级侧（骨架占位，CI 首次跑到 `defconfig` 仍会报错，属预期）

- [ ] `board.toml` / `configs` / `soc/`：补 SDM845 组件清单与 archive 构建脚本（当前为占位）。
- [ ] 设备树：把 `M0-骨架/dts/polaris.dts` 拷入 `dts/`；memory 节点待真机 `/proc/device-tree` 核实（S3 §4）。
- [ ] ADT：基线身份的 ADT 接线；现有 `R15-ADT生成/polaris-macos27.adt` 是 macOS 27 身份，arm64 基线需另出（R15）。
- [ ] 板级驱动 archive：UFS（M1）、GOP 显示 + 触摸（M3）、Wi-Fi/BT/音频（M4）——当前 defconfig 里全部注释，等驱动写出再打开。
- [ ] 子模块：SDM845 驱动仓的 git submodule（参照 7HE `.gitmodules` 结构）。
- [ ] 后续阶段再补：UEFI FD + `polaris.dtb`、payload、boot.img、userdata（本 workflow 刻意未含）。

### 4.3 尚未验证的风险（首跑留档）

- runner 空闲磁盘能否瞬时容纳 25 GiB 级 IPSW（规格 14 GB SSD 与 IPSW 体量有矛盾；首步 `df -h` 探针已在 `select-xcode.sh` 内）。
- 首次全量 fetch + 编译能否在 360 min 内跑完（参照栈有成功 run，时长未采到）。
- Apple OSS 源在 runner 网络下的可达性（本机 R06 实测 10 源 4 不通，runner 网络不同）。

## 5. 没有 GitHub 的降级方案（不愿给 GitHub 时）

| 路线 | 准备工作 | 现状卡点 |
| --- | --- | --- |
| 本机装完整 Xcode 26.6 | 免费 Apple ID 登 `developer.apple.com/download/all` 取 `.xip`；先腾 ~60 GB；`xip --expand` 到用户目录 + `DEVELOPER_DIR` 指过去 | **本机 macOS 15.7.4 上限 Xcode 26.3；26.6 需 Tahoe 26.2+**，系统先升级；26.3 clang 在 -Werror 下被拒过（j606f 记录），不推荐 |
| Linux 交叉工具链 | 一台 ≥8 核 / 16 GB / 40 GB 的 glibc Linux；root 跑 `scripts/linux/setup-toolchain.py`；arm64 17.7.11 基线可走 Linux 链（7HE README:136） | 本机云主机 2 vCPU / 3.9 GB / 9.7 GB 不够格；arm64e macOS27 全套在 Linux 无 7HE 实证 |
| 他 Mac / 云 Mac 代编 | 借一台 26.6+ Mac（或 AWS `mac1.metal` / MacStadium / MacInCloud），拉同源码 + IPSW 跑完回传 Mach-O 与日志 | 协调成本；板级改动每轮都要重传树 |

## 6. 排错速查

- **`No Xcode installation found`**：runner 镜像轮换导致 26.6 目录名变化；`xcode` 输入显式填镜像里有的版本号。
- **`xcodebuild` / `iphoneos SDK` 报错**：确认 `DEVELOPER_DIR` 已写入 `GITHUB_ENV`，且步骤在 select-xcode 之后。
- **`kernel.macho` 缺失**：先看 artifact 里 `kernel-*.log`；bootstrap pass 停在链接是无 archive 时的预期行为，archive 步骤才是闸门（kernel.py:207-232）。
- **私有仓拉源 401/403**：在仓库 Secret 加 `UNIXNU_DEVICE_TOKEN`；本骨架自检出仓一般不需要。

## 7. 边界

- 本骨架不含任何固件 blob、IPSW、预编译 Mach-O；`.gitignore` 已拦截此类产物入库。
- 未执行任何 push、未登录 GitHub；未对手机做 adb/fastboot 写操作；未 sudo；未改动工作区既有产出。
