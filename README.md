# HumanTalk CLI 测试样例

## 文件夹

- `inputs/`：测试原始文件（含长文及编码异常样例）。
- `outputs/`：模型返回的润色结果，按测试名和时间戳命名。
- `records/`：已有及后续实验记录，分别保存 CSV 汇总和 JSONL 详情。
- 根目录保留运行脚本、样例生成脚本与测试说明。

样例按 CLI 实际能力准备：输入按 UTF-8 文本读取，Markdown 有明确支持；TXT、CSV 和 HTML 是文本载体。`sample.html` 测的是“把 HTML 源码当普通文本输入”，不是 URL 抓取或文章摘要解析。CLI 不解析 DOM，也不承诺 HTML 结构有效。URL/摘要场景和内置 prompt 的准确边界见 [prompt-and-url-test.md](prompt-and-url-test.md)。

## 运行

在 PowerShell 执行：

```powershell
Set-Location 'C:\Users\ASUS\Desktop\humantalk\HumanTalk-zjunlp\HumanTalk-main'
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-test.ps1' -Case markdown
```

首次准备长文与编码样例：`python 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\prepare-fixtures.py'`

测试名：`txt`、`markdown`、`html`、`csv`、`long`。脚本默认用仓库中的虚拟环境 CLI 和 Q8_0 GGUF。每次调用都会重新加载模型；此前 2,400 字样例约需 6 分钟，不要一次连续跑全部。`long` 超过 6,000 字，会触发切分。

每次追加到 `records/results.csv`（便于表格查看）和 `records/results.jsonl`（保留完整 CLI JSON 统计），包括时间、测试名、绝对输入/输出路径、执行命令、退出码、是否成功、耗时、文件字节数、分块/重试/保留原文数量和错误信息。输出按时间戳保存，不覆盖原件。

补测记录另存为 `records/long-retests.jsonl`（长文两次补跑）和 `records/retest-summary.md`（异常输出、哈希对比和结论）。

## 异常用例

逐条运行异常用例并自动记到 `records/exception-results.csv`（表格）和 `records/exception-results.jsonl`：

```powershell
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-exception.ps1' -Case missing
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-exception.ps1' -Case empty
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-exception.ps1' -Case bad-backend
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-exception.ps1' -Case utf16
& 'C:\Users\ASUS\Desktop\humantalk\cli-tests\prepared\run-exception.ps1' -Case unreachable-server
```

这些分别检查缺文件、空内容、无效参数、非 UTF-8 编码、不可达服务。预期都是非零退出；不可达服务和错误编码目前可能给出 traceback，可借此发现异常处理缺口。不可达服务只连本机 1 端口，不调用外部 API。输出目录不存在会在推理完成后才报错，可能浪费数分钟，因此不放进自动异常组。

## 长文验收

检查 JSON 的 `chunks` 大于 1、`chars_in` 与原文长度匹配、`kept_original` 为 0；对照输出检查标题、代码块、表格顺序，数字与术语，纯代码块是否原样保留，并人工抽查分块边界的语义衔接。当前统计不含每块原文，不能只凭日志证明逐字覆盖。

