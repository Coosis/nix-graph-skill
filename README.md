# 工程绘图参考库

这套目录用于保存可直接复制、修改和渲染的工程图示例。目标不是展示所有语法，而是为后续工程文档提供一组统一、清晰、容易维护的起点。

## 目录

```text
.
├── STYLE_GUIDE.md             # 跨工具的命名、颜色、布局和连线约定
├── examples/
│   ├── mermaid/               # Markdown 友好，适合快速文档化
│   ├── dot/                   # 自动布局强，适合依赖图和大型拓扑
│   ├── plantuml/              # UML、C4、时序和部署图
│   └── tikz/                  # 论文、正式报告和精细排版
├── skills/engineering-diagrams/ # 可直接安装的 Codex skill
└── scripts/
    ├── render-all.sh          # 批量渲染所有示例
    └── install-codex-skill.sh # 安装/软链接 Codex skill
```

## 安装 Codex skill

保留本仓库 clone，然后执行：

```bash
./scripts/install-codex-skill.sh
```

脚本默认把 `skills/engineering-diagrams` 软链接到
`${CODEX_HOME:-$HOME/.codex}/skills/engineering-diagrams`。也可以把自定义 skills 目录作为唯一参数传入。
如果目标已存在，脚本会拒绝覆盖；不会删除或替换已有 skill。

## 示例覆盖范围

| 场景 | Mermaid | DOT | PlantUML | TikZ |
|---|---:|---:|---:|---:|
| 系统/模块架构 | ✓ | ✓ | ✓ | ✓ |
| 业务/处理流程 | ✓ |  | ✓ | ✓ |
| 数据流 | ✓ | ✓ |  | ✓ |
| 交互/时序 | ✓ |  | ✓ | ✓ |
| 状态机 | ✓ | ✓ |  |  |
| 依赖关系 |  | ✓ | ✓ |  |
| 部署拓扑 |  |  | ✓ |  |

## 工具选择

- **Mermaid**：优先用于 README、设计草稿、评审文档；源码短，修改快。
- **Graphviz DOT**：优先用于依赖图、调用图、数据血缘图，以及节点较多、需要自动布局的图。
- **PlantUML**：优先用于时序图、组件图、部署图、类图等 UML 风格设计文档。
- **TikZ**：优先用于论文、技术报告，或者前三者的排版不够整洁(很多边相交)，需要精确控制尺寸和版式的最终图。

同一张图通常只保留一个“主源码”。只有在文档载体或排版质量确实有不同需求时，才维护多个工具版本。

## 快速渲染

进入 Nix 开发环境后：

```bash
nix develop
./scripts/render-all.sh
```

产物写入 `build/`，不会覆盖源文件。TikZ 会同时生成 PDF、SVG 和 180 DPI PNG，后两者由
flake 内的 `poppler-utils`/`pdftocairo` 转换，不需要额外执行 `nix shell` 或在系统中安装包。

也可以单独渲染：

```bash
# Mermaid
mmdc -i examples/mermaid/system-architecture.mmd \
  -o build/mermaid/system-architecture.svg -b transparent

# Graphviz
dot -Tsvg examples/dot/service-dependencies.dot \
  -o build/dot/service-dependencies.svg

# PlantUML
plantuml -tsvg -o ../../../build/plantuml \
  examples/plantuml/request-sequence.puml

# TikZ / LuaLaTeX
mkdir -p build/tikz build/logs
lualatex -interaction=nonstopmode \
  -output-directory=build/tikz examples/tikz/system-architecture.tex
pdftocairo -svg \
  build/tikz/system-architecture.pdf build/tikz/system-architecture.svg
pdftocairo -png -singlefile -r 180 \
  build/tikz/system-architecture.pdf build/tikz/system-architecture
```

## 新增图的建议流程

1. 先明确图要回答的问题，只表达一个主要视角。
2. 从最接近的示例复制，而不是从空文件开始。
3. 删除无关元素，再替换节点和关系。
4. 遵守 `STYLE_GUIDE.md` 中的颜色和线型语义。
5. 渲染后检查：阅读顺序、交叉线、标签、字号、黑白打印效果。
6. 源文件与工程文档一起提交；渲染产物是否提交由项目约定决定。
