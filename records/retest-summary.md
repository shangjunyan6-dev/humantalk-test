# 补测记录（2026-12-08）

## 异常用例

| 用例 | 退出码 | 实际返回 |
|---|---:|---|
| UTF-16 文件 | 1 | `UnicodeDecodeError: 'utf-8' codec can't decode byte 0xff in position 0`，伴随 Python traceback。 |
| 不可达服务（`http://127.0.0.1:1/v1`） | 1 | `urllib.error.URLError` / `WinError 10061`，本机连接被拒绝，伴随 Python traceback。 |

两项均能失败退出，但错误以 traceback 暴露，尚未转换为简洁、可操作的 CLI 错误提示。不可达服务仅访问本机回环地址，没有调用外部 API。

为保存原始输出，2026-12-08 又通过 `run-exception.ps1` 重跑了这两个用例，完整 stdout/stderr 已写入 `exception-results.jsonl`。UTF-16 traceback 以 `UnicodeDecodeError` 结束。不可达服务本次在当前执行环境中得到 `PermissionError: [WinError 10013]`，随后包装为 `urllib.error.URLError`；这是本机网络权限阻止了连接尝试，和此前补测记录的 `WinError 10061`（连接被拒绝）不同。因此本次重跑不能复现端口拒绝，原始端口拒绝结果仍以此前记录为准。

此前已测的 missing、empty、bad-backend 结果仍保留在 `exception-results.csv` 和 `exception-results.jsonl`。

## 长文补跑

输入：`../inputs/long.md`（8,045 字符；该文件未修改）

| 轮次 | 退出码 | 是否生成输出 | 耗时 | 输出字节数 |
|---|---:|---|---:|---:|
| 1 | 0 | 是 | 492.75 秒 | 19,989 |
| 2 | 0 | 是 | 519.25 秒 | 19,989 |

输出文件：`../outputs/long-retest-1.md`、`../outputs/long-retest-2.md`。三份文件（输入和两次输出）的 SHA-256 完全相同：

`82E7EBE1762F55DF56291A6545B8092E5EA479622387966CE345356E17CC9EE8`

结论：两轮都正常返回并生成文件，但结果与原文逐字节相同，因此只能算“有返回”，不能算“长文润色成功”。这与先前长文测试中多个分块被保留原文的情况一致。

## 长文原因诊断（第 3 次）

使用 `--json` 对同一输入再次诊断，退出码 0，backend 为 `llamacpp`，按 6,000 字符上限分为 3 块；3 块均在首次检查失败后重试一次，随后仍因 `too_short` 被标记为 `kept_original`，最终全部保留原文。JSON 中 `similarity: 1.0`，输出与输入完全一致。

这次长文“有输出但没润色”的直接原因已确认：分块模型生成结果被 CLI 的最小长度检查拒绝，重试仍失败后触发原文回退。检查只看长度和少数格式标记，不评估语义或润色质量。它能解释这次输出，但还不能单凭这一轮确定模型为何生成过短内容（例如上下文/停止条件、模型对长块的响应等），后续需用不同分块长度和逐块原始响应进一步定位。
