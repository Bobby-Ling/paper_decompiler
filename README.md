# paper-decompiler

怎样正确地修改、翻译一篇论文？文档是高度结构化的知识产物，PDF 为了排版确定性，牺牲了大量文档语义，相当于是文档编译后的产物。`paper-decompiler` 提示 Agent 将 PDF「反编译」回可编辑、可编译的原生 Typst 源码，并进一步提供翻译能力。

我们提供一份 [Skill](skills/paper-decompiler/SKILL.md) 和一份 [Typst 模板](skills/paper-decompiler/assets/template.typ)。怎样读 PDF、怎样提取图表、怎样组织工作，交给能处理 PDF 的 Agent 自己决定。

## 使用

请 Agent 安装本 [Skill](skills/paper-decompiler/SKILL.md)。

> 用 $paper-decompiler 翻译这篇论文。

默认生成原文、译文、左右对照和上下对照四版 PDF。四版共用同一份 Typst 源码。想换一个术语、修正一条公式或调整图片位置，可以直接修改 `src/` 并编译，如：

```sh
typst compile --input edition=parallel src/main.typ build/parallel.pdf
```
