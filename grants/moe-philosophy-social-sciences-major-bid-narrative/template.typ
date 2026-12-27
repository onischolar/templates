#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(
    paper: "a4",
    margin: (x: 89.85pt, y: 72pt),
    footer-descent: 23.8%,
    footer: align(center, text(font: latin-serif, size: 9pt, top-edge: 9pt,
      context counter(page).display("1"))),
  )
  counter(page).update(8)
  set text(font: zh-strong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 8.8pt, spacing: 8.8pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show heading: set block(above: 8.8pt, below: 8.8pt, sticky: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let sl(k) = slots.at(k, default: [])
  let value(n, suffix) = meta.at("subproject_" + str(n) + "_" + suffix, default: "")
  let has(x) = x != [] and x != [ ] and x != "" and x != none
  let page-new() = pagebreak(weak: true)
  let major(t, before: 11.5pt, after: 6.1pt) = {
    v(before)
    block(width: 100%, above: 0pt, below: after, sticky: true, text(size: 16pt, weight: "bold", top-edge: 16pt, t))
  }
  let fitted(h, x, where: left + horizon) = block(height: h, align(where, x))
  let cap(name, w, h) = block(width: w, above: 0pt, below: 0pt, sticky: true,
    stroke: .5pt, inset: (x: 5.45pt), fitted(h, strong(name)))
  let framed(body, guide, w, h) = {
    let empty = not has(body)
    block(width: w, above: 0pt, below: 0pt, breakable: not empty, height: if empty { h } else { auto },
      stroke: (left: .5pt, right: .5pt, bottom: .5pt), inset: (x: 5.45pt, y: 5.1pt),
      if empty { guide } else {
        set par(first-line-indent: (amount: 21pt, all: true))
        show heading: set par(first-line-indent: 0pt)
        show table.cell: set par(first-line-indent: 0pt)
        show figure.caption: set par(first-line-indent: 0pt)
        body
      })
  }
  let panel(name, body, guide, w, cap-height, body-height) = {
    cap(name, w, cap-height)
    framed(body, guide, w, body-height)
  }
  major([三、课题论证], before: 23.2pt)
  panel([表2.研究状况和选题价值（4000字以内）], sl("state-of-research"),
    [填写参考提示：1.国内外相关研究的学术史梳理或综述，对已有相关代表性成果及观点做出科学、客观、切实的分析评价。2.说明研究可进一步探讨、发展或突破的空间，具体阐明本选题相对于已有研究的学术价值、应用价值和社会意义，尤其在服务国家重大战略或推动构建中国哲学社会科学自主知识体系方面发挥的重要作用。],
    428.2pt, 24.6pt, 619.6pt)
  page-new()
  panel([表3.总体框架和预期目标（10000字以内）], sl("body"),
    [填写参考提示：1.本课题内含的总体问题、研究对象和主要内容，总体研究框架和子课题构成，子课题与总课题之间、子课题相互之间的内在逻辑关系。2.本课题研究在学术思想理论、学科建设发展、资料文献发现利用或实践运用、服务决策等方面的预期目标。],
    428.9pt, 26pt, 627.8pt)
  page-new()
  panel([表4.研究思路和研究方法（4000字以内）], sl("methods"),
    [填写参考提示：1.本课题的总体思路、研究视角和研究路径，具体阐明研究思路的学理依据、科学性和可行性。2.针对本课题研究问题拟采用的具体研究方法、研究手段和技术路线，说明其适用性和可操作性（本项重点填写）。],
    429.6pt, 28.5pt, 623.4pt)
  page-new()
  panel([表5.重点难点和主要创新之处（4000字以内）], sl("innovation"),
    [填写参考提示：1.本课题拟解决的关键性问题和重点难点问题，分别阐述提炼这些问题的理由和依据。2.本课题研究在问题选择、学术观点、研究方法、分析工具、文献资料、话语体系等方面的突破、创新或推进之处（本项重点填写）。],
    432.4pt, 27.7pt, 646.1pt)

  let blind = meta.is_blind
  let enabled = (1, 2, 3, 4, 5).filter(n =>
    has(sl("subproject-" + str(n))) or has(value(n, "title"))
    or (not blind and (has(value(n, "leader")) or has(value(n, "institution")))))
  let topic-guide = [填写参考提示：1.本子课题拟解决的主要问题和重点研究内容，研究思路和研究方法，研究计划和任务分工，研究目标和预期成果；2.子课题负责人学术简介、相关代表性成果（限5项）及其主要观点和同行评价等；3.子课题组成员的基本构成及相关代表性成果（限5项）简介。]
  for (i, n) in (if enabled.len() == 0 { (1,) } else { enabled }).enumerate() {
    page-new()
    let w = 428.9pt
    cap([表6.子课题结构和主要内容（每个子课题2000字以内）], w, 26.7pt)
    block(width: w, sticky: true, above: 0pt, below: 0pt,
      table(columns: (1fr,) * 4, stroke: (x,y) => if y == 0 {(top: none, left: .5pt, right: .5pt, bottom: .5pt)} else {.5pt},
        inset: (x: 5.45pt, y: 4pt), align: center + horizon,
        table.cell(colspan: 4, align: left + horizon,
          fitted(22.2pt, [子课题名称（之#numbering("一", i + 1)）：#value(n, "title")])),
        fitted(22.2pt, [负责人姓名], where: center + horizon), if not blind { value(n,"leader") },
        [承担单位], if not blind { value(n,"institution") },
      ))
    framed(sl("subproject-" + str(n)), topic-guide, w, 578.5pt)
    block(width: w, above: 5.1pt, below: 0pt,
      [注：除规模较大项目外，子课题一般不超过5个。请自行复制本表之二、之三、…])
  }

  page-new()
  let source-data = sl("research-sources")
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let references = if has(source-data) or has-bib {
    source-data
    if has-bib { parbreak(); render-bib(sl("bibliography")) }
  } else { [] }
  panel([表7.参考文献和研究资料（2000字以内）], references,
    [填写参考提示：1.按引用文献规范列出本课题研究所涉及的主要中外参考文献。2. 基本文献资料的总体分析和代表性文献资料的概要介绍，简要说明重要文献资料的选择依据、获取途径和利用方式。],
    430.7pt, 28.5pt, 642.8pt)

  page-new()
  major([四、研究计划], before: 7.55pt, after: 8pt)
  panel([表9. 研究进度和任务分工（2000字以内）], sl("research-plan"),
    [填写参考提示：1.本课题研究的实地调研（或实验）方案、资料文献搜集整理方案、总体进度安排和年度进展计划。2.首席专家和核心成员的具体任务分工和每年投入时间（月）。3.主要阶段性成果和最终成果的名称、形式、字数，成果出版或发表、宣传推介的方式和计划。],
    431pt, 24.6pt, 615.1pt)
}
