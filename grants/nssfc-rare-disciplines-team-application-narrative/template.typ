#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(
    paper: "a4",
    margin: (top: 85.05pt, right: 56.7pt, bottom: 70.9pt, left: 70.9pt),
    footer-descent: 22.5%,
    footer: align(center, text(font: latin-serif, size: 9pt, top-edge: 9pt,
      context counter(page).display("1"))),
  )
  counter(page).update(4)
  set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 8.8pt, spacing: 8.8pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }

  let get(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != [ ] and x != none
  let field(k) = {
    let x = meta.at(k, default: none)
    if x != none { str(x) }
  }
  let title(t, before: 8pt, after: 20.85pt) = {
    v(before)
    block(width: 100%, above: 0pt, below: after, sticky: true,
      align(center, text(font: zh-sans, size: 16pt, top-edge: 16pt, t)))
  }
  let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 21pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let prompt(n, items) = {
    text(size: 12pt, weight: "bold")[填写参考提示（#n 字以内）：]
    parbreak()
    for x in items {
      x
      parbreak()
    }
  }
  let panel(x, guide, height: auto, width: 100%, side-only: false) = {
    let empty = not has(x)
    let border = if side-only { (left: .5pt, right: .5pt, bottom: .5pt) } else { .5pt }
    block(
      width: width, height: if empty { height } else { auto },
      inset: (x: 5.45pt, y: 5.8pt), stroke: border,
      breakable: not empty, above: 0pt, below: 0pt,
      if empty { guide } else { x },
    )
  }
  title([二、首席专家情况], before: 26.55pt)
  panel(prose(get("chief-profile")), prompt(2000, (
    [1.本人学术简历，在相关领域所获重要科研奖励或学术荣誉。],
    [2.主要研究领域、与申请课题相关的学术积累、代表性成果及基本观点等。],
    [3.作为学术带头人组织相关领域的学术团队开展课题研究、推动学科建设和人才培养等方面的情况。],
  )), height: 620pt, width: 473.2pt)

  pagebreak(weak: true)
  title([三、学术团队情况], before: 7.55pt)
  panel(prose(get("team-profile")), prompt(3000, (
    [1.学术团队的重点研究领域和主要学术优势。],
    [2.核心团队成员的基本情况及主要代表性成果。],
    [3.学术团队成员的合作基础及长期研究方向。],
  )), height: 638pt, width: 483.1pt)

  pagebreak(weak: true)
  title([四、学术团队建设规划], before: 43.35pt)
  panel(prose(get("team-plan")), prompt(5000, (
    [1.资助期间对相关研究领域学科建设的基本设想和工作计划。],
    [2.对相关研究领域人才梯队建设特别是青年人才培养的工作计划。],
    [3.拟重点聚焦的研究领域和研究方向。],
  )), height: 605pt, width: 483.1pt)

  pagebreak(weak: true)
  title([五、课题设计论证], before: 41.35pt, after: 18.15pt)
  let body = get("body")
  let bib = get("bibliography")
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let design = if has(body) or has-bib {
    prose(body)
    if has-bib {
      block(above: 8.8pt, below: 0pt, render-bib(bib))
    }
  } else { [] }
  let completion = field("completion_month")
  let rh(n, label) = block(height: n, align(center + horizon, label))
  pad(left: -1.7pt, {
    block(width: 474.35pt, above: 0pt, below: 0pt, sticky: true,
    table(
      columns: (99.25pt, 70.9pt, 127.55pt, 85.05pt, 91.6pt),
      stroke: .5pt, align: center + horizon, inset: (x: 3pt, y: 4pt),
      rh(26.1pt, [课题名称]), table.cell(colspan: 4, meta.title),
      rh(23.9pt, [关键词]), table.cell(colspan: 4, meta.keywords_list.join(" ")),
      rh(23.5pt, [涉及学科]), table.cell(colspan: 4, field("disciplines")),
      rh(31.1pt, [预期 \ 成果]), field("outcome_types"), strong[A.专著 B.论文集 C.研究报告 D.其他],
      [最终成果字数 \ （千字）], field("outcome_length"),
      rh(43pt, [申请经费（万）]), field("funding_requested"), [计划完成时间],
      table.cell(colspan: 2, if completion == none { [年　　月] } else { completion }),
    ),
    )
    panel(design, prompt(30000, (
    [基于学术团队建设规划，对拟开展重大课题研究的总体框架、预期目标和研究思路进行论证，包括：],
    [1.选题依据，包括研究对象及所要解决的问题。],
    [2.研究的学术和文化价值。],
    [3.研究综述，对已有相关代表性成果及观点作出评价。],
    [4.主要研究内容。],
    [5.研究的整体思路、总体框架、研究方法及可行性。],
    [6.研究的总体进度安排和课题组成员的具体任务分工。],
    )), height: 421.4pt, width: 474.35pt, side-only: true)
  })
}
