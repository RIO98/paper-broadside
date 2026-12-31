# 新主张 · https://aclanthology.org/2026.acl-long.1077

## 一句话标题

TED-TTS 正文说选 3 个注意力头，附录与发布代码都只选 1 个

## 一分钟读懂

这篇论文让语音合成在一句话里切换多种情绪，靠一个"对齐器"判断当前读到哪个词。对齐器要从 Transformer 的几十个注意力头里挑可靠的一个来用。正文 §5.2 说最终版挑最可靠的 3 个头（k=3），并据此报告对齐误差降到 0.157；附录 B 和公式 (1) 却写的是挑"一个"头。我核对了发布的代码：默认路径只选 1 个头，命令行也只开放单头选项，仓库里没有"3 个头平均"的版本。正文、附录、代码三者对不上，读者无法确定报告结果用的是哪种。

## 原说法

§5.2："Top-k most reliable attention heads are selected with k=3 … reduces MAE to 0.157"。附录B Step 3："selects a single layer/head"；Eq.(1)亦为单头argmax。

## 动手核对

打开 github.com/Simon-leong/TED-TTS 的 indextts/gpt/hmm.py，看第 184 行 best_idx_local 是怎么得到的：是对分数取 argmax（选一个），还是取前 k 个再平均？再看 infer_single.py 第 97 行 --method 的可选值有几个、默认是什么。

## 核对结果

hmm.py:184 对分数取 argmax，单头；model_v2.py:759 enable_std_head_prune=False；infer_single.py:97 的 --method 只有 "hmm" 与 "max_head"。k=3 分支（model_v2.py:909-918）走贪心更新且命令行不可达。静态阅读，未运行。

## 证据边界

论文实验可能用了未发布的 k=3 版本，或 §5.2 是笔误；无论哪种，发布代码不实现正文描述，表 7 与图 5 中"Ours"的来源实现无法从仓库确认。论文报告的数值本身未被质疑，也未重跑。

## 来源定位

https://aclanthology.org/2026.acl-long.1077 ACL 2026 pp.23485–23508：§5.2（p.23493）、附录 B Step 3（p.23499）、Eq.(1)、Algorithm 1、附录 D.2；https://github.com/Simon-leong/TED-TTS 提交 36ffc3e2de346156baa7d60a1749ca4a9365625b：indextts/gpt/hmm.py:113-198、indextts/gpt/model_v2.py:759、:895-918、:994-1077，infer_single.py:97，infer_batch.py:139

## 调查记录

### 论文与版本

- Proceedings of ACL 2026 (Volume 1: Long Papers), pp.23485–23508, DOI 10.18653/v1/2026.acl-long.1077。arXiv 2601.03170 v1（2026-01-06，旧题名）、v2（2026-05-17）。ACL 与 v2 的表格、公式、附录文字逐项一致。
- 作者：Qifan Liang*、Yuansen Liu*、Ruixin Wei*、Nan Lu、Junchuan Zhao†、Ye Wang，School of Computing, NUS。
- 代码：github.com/Simon-leong/TED-TTS，main，提交 **36ffc3e2de346156baa7d60a1749ca4a9365625b**（2026-05-18，仓库创建于 2026-05-16；README 声明 Apache-2.0，仓库内无 LICENSE 文件）。
- 访问日期 2026-12-31。本机无 Python，**未运行作者代码**；所有代码结论为静态阅读。

### 核对路径

1. 入口：`infer_single.py:97` / `infer_batch.py:139` `--method` 默认 `"hmm"`，choices `["hmm","max_head"]`；模式 3/4/5 走此参数。`infer_v2.py:633-646` 把 `method` 传入 `inference_speech`。
2. 分派：`model_v2.py:690-1103` `detect_emotion_twist` 六个分支：`eos`（IndexTTS2 基线）、`hmm`、`max_head`、`max_topk`、`mas`、`wo_align`。
3. `hmm` 分支（`:703-795`）：`:759` 构造 `StreamingHMMAligner(num_beams=B, num_text_tokens=Sk, device=..., enable_std_head_prune=False)`；`:763` 调用 `self.hmm.step`。
4. `hmm.py:200-278` `step()`：`:229` 先验预测；`:236` 对先验做高斯平滑；`:237` 调 `_select_best_head_loglik`。
5. `hmm.py:135-198` `_select_best_head_loglik`：`:177` 评分 `scores = Σ attn_norm · log_prior`；`:184` `best_idx_local = torch.argmax(scores, dim=0)` → **单个头**；`:189` 取该头。`:154-169` 的可选剪枝按 std 保留 `std_head_topk=10` 个候选，再 argmax，**无平均**，且默认关闭。
6. `max_topk` 分支（`model_v2.py:895-918`）：k=3 加权平均，但走贪心更新（对应论文附录 D.2 的对照变体"Top-k + Greedy"），CLI 不可达。
7. `mas` 分支（`:994-1077`）：按均值注意力取单头 + `_update_mas_mu_w2`（对应对照变体"Max Head + MSA"），CLI 不可达。
8. 全仓库无"Top-k=3 加权平均 + MSA 更新"的分支。

### 论文内部矛盾

- §5.2：Top-k，k=3 → MAE 0.157（"Ours"）。
- 附录 B Step 3 / Eq.(1) / Alg.1 第 33 行：单头 argmax。
- 附录 D.2：把 "Top-k + Greedy" 与 "Max Head + MSA" 列为对照变体，与图 5 四个面板一致（Max Head+Greedy 0.426、Top-k+Greedy 0.363、Max Head+MSA 0.216、Ours 0.157；图内标注经 arXiv v2 高清图核对，与正文 0.216/0.157 一致）。
- 代码 `hmm` 分支 = 单头 + 高斯平滑 + MSA 更新，与附录 B 一致、与 §5.2 不一致。

### 同一步骤的其他代码–公式差异（未单独成稿）

- **Eq.(1) 评分方向**：论文 (l*,h*) = argmax π̂ᵀ log A（先验加权 log 注意力）；代码 `hmm.py:177` 为 Σ Â · log G(π̂)（注意力加权 log 平滑先验），docstring 自述"negative cross-entropy between the head distribution and the prior"。交叉熵不对称，可给出不同头。最小样例（`evidence/a1_recompute.ps1` (b)）：π̂=[0.4,0.4,0.2]，X=[0.01,0.79,0.20]，Y=[0.35,0.35,0.30] → 论文选 Y（−1.081 > −2.258），代码选 X（−1.055 > −1.124）。
- 代码另有 `center<1.0` 的头拒绝规则（`hmm.py:180-182`）、对 floor(上次对齐) 之前位置的硬置零（`:247-251`），论文未提。
- 段切换阈值：Alg.1 `> b_m`；代码 `model_v2.py:766` `>= b_m + 0.5`。

### 反向核查与最强替代解释

- 读图误差已排除：图 5 标注用 arXiv v2 原图核对。
- 版本差异已排除：ACL 文本与 arXiv v2 文本一致。
- 替代解释：实验用了未发布版本；或 §5.2 笔误。两者都不能让发布代码与正文一致。
- 未做：未运行；未读 `transformers_generation_utils.py`（252 KB）；未联系作者。

### 结论边界

可复核的论文内部矛盾与论文–代码不一致。不涉及数值真实性判断；说明的是发布代码不实现 §5.2 的描述，"Ours"结果的来源实现无法确认。

### 附件

- `evidence/a1_recompute.ps1`：Eq.(1) 两种评分的最小样例复算脚本，投稿人自写，允许公开。
- `evidence/a1_recompute_output.txt`：脚本输出。
- `evidence/code_excerpts.md`：上述行号的代码摘录（Apache-2.0，按 README 声明引用，仅摘必要行）。

### AI 参与

ZCode（GLM-5.4）完成全文提取、静态代码核对与复算；操作者确认了审查范围，本人逐项核对、利益关系与授权确认由操作者在 PR 中记录。
