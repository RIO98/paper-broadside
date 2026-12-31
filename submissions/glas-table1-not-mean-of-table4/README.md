# 新主张 · https://doi.org/10.1145/3672400

## 一句话标题

GLAS 表 1 的 WildSketch 与 XM2VTS 分数不是表 4 三种条件的平均

## 一分钟读懂

论文提出把人脸草图转成照片的方法GLAS，在五个数据集上与六种方法比较（FSIM越高、LPIPS越低越好）。论文称表1是"分别用4、2、1张参考草图各做一次再取平均"。把表4的三个数平均，20个格子里16个对得上，4个对不上：数据集WildSketch的FSIM印0.9494，平均应是0.9393；XM2VTS的LPIPS印0.1151，平均应是0.1451。四处偏差都有利于新方法。摘要"FSIM至少提高0.0126"按表4重算只有0.0105。哪张表对，论文没说。

## 原说法

ACM TOMM 2024论文§4.2引出表1时称"the experimental data is the average value of each metric under three conditions"（三种条件设定见§4.1）；摘要据此称FSIM至少提高0.0126、LPIPS三项分别降低0.0610、0.0883、0.0719。

## 动手核对

打开表 4，找到 WildSketch 行的 FSIM 一栏：N1=0.9421，N2=0.9380，N3=0.9378。把三个数相加除以 3，保留四位小数。再到表 1 的 WildSketch 行看 GLAS 的 FSIM。两个数一样吗？再用同样方法算 XM2VTS 的 LPIPS(alex)：0.1380、0.1484、0.1489。

## 核对结果

复算：(0.9421+0.9380+0.9378)/3=0.9393，表1印0.9494，高0.0101。(0.1380+0.1484+0.1489)/3=0.1451，表1印0.1151，低0.0300。另两格WildSketch的LPIPS各低0.0100。其余16格在±0.0005内吻合。按印刷值复算，未复现实验。

## 证据边界

可能只是表 4 录入错、表 1 才对；无论哪张错，论文自身不一致，读者无法确定这两个数据集上的真实分数。其余 16 格仍显示 GLAS 领先，"优于现有方法"的总体结论可能不变，但摘要幅度存疑。

## 来源定位

https://dl.acm.org/doi/full/10.1145/3672400 ACM TOMM Vol.20 Issue 10 Article 325（2024-10-29），表 1、表 4，§4.1 Experimental Settings（三种草图数量的设定）与 §4.2 Comparison with SOTAs（"average value of each metric under three conditions"），摘要；复算脚本见 evidence/a4_recompute.ps1

## 调查记录

### 论文与版本

- ACM Transactions on Multimedia Computing, Communications, and Applications, Vol.20, Issue 10, Article 325, pp.1–24, 2024-10-29. DOI 10.1145/3672400.
- 作者：Yongkang Li, Qifan Liang, Zhen Han, Wenjun Mai, Zhongyuan Wang（武汉大学国家多媒体软件工程技术研究中心 / 湖北多媒体与网络通信工程重点实验室）。
- 访问日期 2026-12-31。全文经 dl.acm.org/doi/full HTML 文本提取；PDF（>10MB）未下载，未核对排版加粗。
- 无代码发布。OpenReview 有修订记录 fi3gfW2vLL，需人机校验，未读。

### 核对方法

把表 1 的 GLAS 行与表 4 的 N1/N2/N3 三列逐格比较：mean(N1,N2,N3) 与表 1 之差。表 2 的 S6 行与表 1 GLAS 行 20 格逐一相同，故不一致同样影响表 2。完整脚本与输出见 `evidence/`。

| 数据集 | 指标 | 表 1 | mean(表 4) | 差 |
|---|---|---|---|---|
| WildSketch | FSIM | 0.9494 | 0.9393 | +0.0101 |
| XM2VTS | LPIPS(alex) | 0.1151 | 0.1451 | −0.0300 |
| WildSketch | LPIPS(alex) | 0.2036 | 0.2136 | −0.0100 |
| WildSketch | LPIPS(squeeze) | 0.3337 | 0.3437 | −0.0100 |

其余 16 格：15 格差 ≤0.0001，XM2VTS LPIPS(squeeze) 差 −0.0005。

### 对摘要数字的影响

摘要四个数字均可复现为"GLAS 五数据集均值 − ManiFest 五数据集均值"（ManiFest 是四项指标平均排名第二的方法）：FSIM +0.01256、alex 0.06102、squeeze 0.08826、vgg 0.07194。把四个偏差格替换为表 4 均值后：FSIM +0.0105、alex 0.0530、squeeze 0.0863、vgg 不变；WildSketch FSIM 变为 0.9393，与 ManiFest 的 0.9393 打平。

### 其他文本–表格不符（同篇，未单独成稿）

§4.3/4.4 五个"平均"值与表 2/3 不符：S4 vs S1 的 LPIPS(vgg) 降 0.0854（复算 0.0954）；S6 vs S4 的 LPIPS(vgg) 降 0.0206（复算 0.0106）；S4′ vs S4 的 FSIM 降 0.0072（复算 0.0070）；S6′ vs S6 的 FSIM 降 0.0025（复算 0.0031）、LPIPS(vgg) 升 0.0056（复算 0.0036）。§4.3 其余与 §4.5 全部数字可复现。

"at least improves FSIM by an average of 0.0126"：按逐数据集最强对手算，平均 +0.0092，最小 +0.0046（CUFSF）；0.0126 只对"固定对照 ManiFest"成立。

### 反向核查与最强替代解释

- 两次独立文本提取的重叠单元格一致，排除提取错误。
- 若表 4 来自不同随机种子的独立运行且 WildSketch 方差大，可解释偏差；但 15 格精确到 0.0001 说明表 1 确由表 4 这组数平均而来，方差解释不成立。
- 三个 LPIPS 偏差呈相邻数字差（0.1151/0.1451、0.2036/0.2136、0.3337/0.3437），像录入错误；无法判断错误在表 1 还是表 4。
- 未做：未获取 PDF 核对排版；未复现任何指标；未读 OpenReview 版本。

### 结论边界

可复核的文本–表格不一致。不涉及对实验本身的判断；说明的是读者无法从论文确定 WildSketch 与 XM2VTS 上的真实分数，而摘要头条数字依赖这些格。

### 附件

- `evidence/a4_recompute.ps1`：从印刷表格值复算全部均值与差值的 PowerShell 脚本，投稿人自写，允许公开。
- `evidence/a4_recompute_output.txt`：脚本输出。

### AI 参与

ZCode（GLM-5.4）完成全文提取、表格比对与复算脚本；操作者确认了审查范围，本人逐项核对、利益关系与授权确认由操作者在 PR 中记录。
# 新主张 · https://doi.org/10.1145/3672400

## 一句话标题

GLAS 表 1 的 WildSketch 与 XM2VTS 分数不是表 4 三种条件的平均

## 一分钟读懂

论文提出把人脸草图转成照片的方法GLAS，在五个数据集上与六种方法比较（FSIM越高、LPIPS越低越好）。论文称表1是"分别用4、2、1张参考草图各做一次再取平均"。把表4的三个数平均，20个格子里16个对得上，4个对不上：数据集WildSketch的FSIM印0.9494，平均应是0.9393；XM2VTS的LPIPS印0.1151，平均应是0.1451。四处偏差都有利于新方法。摘要"FSIM至少提高0.0126"按表4重算只有0.0105。哪张表对，论文没说。

## 原说法

ACM TOMM 2024 论文 §4.1：表 1 报告各指标在三种样本数条件（每种条件下用 4/2/1 或 8/4/2 张参考草图）下的"平均值"；摘要据此称 FSIM 至少提高 0.0126、LPIPS 三项分别降低 0.0610、0.0883、0.0719。

## 动手核对

打开表 4，找到 WildSketch 行的 FSIM 一栏：N1=0.9421，N2=0.9380，N3=0.9378。把三个数相加除以 3，保留四位小数。再到表 1 的 WildSketch 行看 GLAS 的 FSIM。两个数一样吗？再用同样方法算 XM2VTS 的 LPIPS(alex)：0.1380、0.1484、0.1489。

## 核对结果

复算：(0.9421+0.9380+0.9378)/3=0.9393，表1印0.9494，高0.0101。(0.1380+0.1484+0.1489)/3=0.1451，表1印0.1151，低0.0300。另两格WildSketch的LPIPS各低0.0100。其余16格在±0.0005内吻合。按印刷值复算，未复现实验。

## 证据边界

可能只是表 4 录入错、表 1 才对；无论哪张错，论文自身不一致，读者无法确定这两个数据集上的真实分数。其余 16 格仍显示 GLAS 领先，"优于现有方法"的总体结论可能不变，但摘要幅度存疑。

## 来源定位

https://dl.acm.org/doi/full/10.1145/3672400 ACM TOMM Vol.20 Issue 10 Article 325（2024-10-29），表 1、表 4，§4.1 "Datasets and Metrics" 关于三种条件的说明，摘要；复算脚本见 evidence/a4_recompute.ps1

## 调查记录

### 论文与版本

- ACM Transactions on Multimedia Computing, Communications, and Applications, Vol.20, Issue 10, Article 325, pp.1–24, 2024-10-29. DOI 10.1145/3672400.
- 作者：Yongkang Li, Qifan Liang, Zhen Han, Wenjun Mai, Zhongyuan Wang（武汉大学国家多媒体软件工程技术研究中心 / 湖北多媒体与网络通信工程重点实验室）。
- 访问日期 2026-12-31。全文经 dl.acm.org/doi/full HTML 文本提取；PDF（>10MB）未下载，未核对排版加粗。
- 无代码发布。OpenReview 有修订记录 fi3gfW2vLL，需人机校验，未读。

### 核对方法

把表 1 的 GLAS 行与表 4 的 N1/N2/N3 三列逐格比较：mean(N1,N2,N3) 与表 1 之差。表 2 的 S6 行与表 1 GLAS 行 20 格逐一相同，故不一致同样影响表 2。完整脚本与输出见 `evidence/`。

| 数据集 | 指标 | 表 1 | mean(表 4) | 差 |
|---|---|---|---|---|
| WildSketch | FSIM | 0.9494 | 0.9393 | +0.0101 |
| XM2VTS | LPIPS(alex) | 0.1151 | 0.1451 | −0.0300 |
| WildSketch | LPIPS(alex) | 0.2036 | 0.2136 | −0.0100 |
| WildSketch | LPIPS(squeeze) | 0.3337 | 0.3437 | −0.0100 |

其余 16 格：15 格差 ≤0.0001，XM2VTS LPIPS(squeeze) 差 −0.0005。

### 对摘要数字的影响

摘要四个数字均可复现为"GLAS 五数据集均值 − ManiFest 五数据集均值"（ManiFest 是四项指标平均排名第二的方法）：FSIM +0.01256、alex 0.06102、squeeze 0.08826、vgg 0.07194。把四个偏差格替换为表 4 均值后：FSIM +0.0105、alex 0.0530、squeeze 0.0863、vgg 不变；WildSketch FSIM 变为 0.9393，与 ManiFest 的 0.9393 打平。

### 其他文本–表格不符（同篇，未单独成稿）

§4.3/4.4 五个"平均"值与表 2/3 不符：S4 vs S1 的 LPIPS(vgg) 降 0.0854（复算 0.0954）；S6 vs S4 的 LPIPS(vgg) 降 0.0206（复算 0.0106）；S4′ vs S4 的 FSIM 降 0.0072（复算 0.0070）；S6′ vs S6 的 FSIM 降 0.0025（复算 0.0031）、LPIPS(vgg) 升 0.0056（复算 0.0036）。§4.3 其余与 §4.5 全部数字可复现。

"at least improves FSIM by an average of 0.0126"：按逐数据集最强对手算，平均 +0.0092，最小 +0.0046（CUFSF）；0.0126 只对"固定对照 ManiFest"成立。

### 反向核查与最强替代解释

- 两次独立文本提取的重叠单元格一致，排除提取错误。
- 若表 4 来自不同随机种子的独立运行且 WildSketch 方差大，可解释偏差；但 15 格精确到 0.0001 说明表 1 确由表 4 这组数平均而来，方差解释不成立。
- 三个 LPIPS 偏差呈相邻数字差（0.1151/0.1451、0.2036/0.2136、0.3337/0.3437），像录入错误；无法判断错误在表 1 还是表 4。
- 未做：未获取 PDF 核对排版；未复现任何指标；未读 OpenReview 版本。

### 结论边界

可复核的文本–表格不一致。不涉及对实验本身的判断；说明的是读者无法从论文确定 WildSketch 与 XM2VTS 上的真实分数，而摘要头条数字依赖这些格。

### 附件

- `evidence/a4_recompute.ps1`：从印刷表格值复算全部均值与差值的 PowerShell 脚本，投稿人自写，允许公开。
- `evidence/a4_recompute_output.txt`：脚本输出。

### AI 参与

ZCode（GLM-5.4）完成全文提取、表格比对与复算脚本；操作者确认了审查范围，本人逐项核对、利益关系与授权确认由操作者在 PR 中记录。
