#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai_disclosure": slots.at("ai_disclosure-blind", default: none))} else {slots}
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: [])
  let has(k) = slot(k) not in (none, [], [ ])
  let m = meta.at("project_type", default: "general")
  let talent = m in ("a", "b")
  let no-header = m in ("a", "c")
  let x = if no-header { 73.8pt } else { 90.1pt }
  let frame-width = if m == "a" { 447.9pt } else { 426.1pt }
  let header = if m == "b" { [安徽省自然科学基金申报书] } else { [安徽省自然科学基金] }
  set document(title: [安徽省自然科学基金报告正文], author: ())
  set page(paper: "a4", header-ascent: 0pt, margin: (x: x, top: if no-header { 102.9pt } else { 81.3pt }, bottom: if no-header { 80pt } else { 86pt }),
    header: if no-header { none } else {
      place(top + right, dy: 48.2pt, text(font: zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, header))
      place(top + left, dy: 66pt, line(length: 100%, stroke: .75pt))
    })
  set text(font: zh-serif, lang: "zh", region: "CN", size: 10.5pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: 7.5pt, spacing: 7.5pt, first-line-indent: (amount: 2em, all: true), justify: false)
  show heading: h => {
    set par(first-line-indent: 0pt)
    block(width: 100%, sticky: true, above: 8pt, below: 6pt, text(font: zh-sans, size: 10.5pt, weight: "bold", h))
  }
  show figure.where(kind: image): it => context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.caption.where(kind: table): set block(sticky: true)
  set figure(gap: 5pt)
  set table(align: left + top, inset: 4pt, stroke: .5pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  let rules = .5pt + black
  let frame(content, empty-height: 90.5pt) = {
    let inner = block(width: 100%, breakable: true, stroke: rules, inset: (x: 5.4pt, y: 4pt), {
      set table(align: left + top)
      if content in (none, []) { block(height: empty-height - 8pt) } else { align(left, content) }
    })
    align(center, block(width: frame-width, breakable: true, inner))
  }
  let top-label(s, indent: 8pt, bold: true, size: 10.5pt) = {
    block(width: 100%, above: 5pt, below: 10.05pt, sticky: true, {
      set text(font: if size == 14pt { zh-serif } else { zh-kai }, overhang: false, size: size, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: 31.2pt - size, spacing: 8pt, justify: false)
      h(indent) + s
    })
  }
  let prompt-frame(rows) = {
    let pad = 5.4pt
    align(center, block(width: frame-width, breakable: true, {
      table(columns: (1fr,), stroke: rules, inset: (x: pad, y: 4pt), align: left + top,
        ..rows.map(r => (
          table.cell(inset: (x: pad, y: 4pt), {
            set par(first-line-indent: 0pt, leading: 7.5pt, spacing: 7.5pt, justify: false)
            text(font: zh-kai, r.first())
          }),
          table.cell(breakable: true, {
            set par(first-line-indent: (amount: 2em, all: true), justify: false)
            if has(r.at(1)) { slot(r.at(1)) } else { v(r.last() - 8pt) }
          }),
        )).flatten())
    }))
  }
  let intro = if has("basis") { slot("basis") + if has("body") and slot("body")!=slot("basis"){parbreak()+slot("body")} } else if has("body") { slot("body") } else { [] }
  let body-intro = if has("bibliography") {
    intro + parbreak() + render-bib(slot("bibliography"), hanging-indent: 16pt)
  } else { intro }
  block(width: 100%, sticky: true, below: 18.8pt, {
    set par(first-line-indent: 0pt)
    text(font: zh-serif, size: 14pt, weight: "bold")[二、报告正文]
  })
  if not talent {
    top-label([（一）立项依据（为什么要开展此项研究，研究的科学技术价值如何)], indent: 10.5pt, bold: false)
    frame(body-intro)
    top-label([（二）研究内容（提纲不做限制，请按照研究工作的自身逻辑撰写。应提炼出特色与创新点、年度研究计划）], indent: 6.2pt)
    frame(slot("research"))
    top-label([（三）研究基础], indent: 10.5pt)
    prompt-frame((
      ([1、研究基础与可行性分析（与本项目相关的研究工作积累和已取得的研究工作成绩，研究风险的应对措施等）], "feasibility", 120pt),
      ([2、工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、全国重点实验室和部门重点实验室等研究基地的计划与落实情况）], "conditions", 84pt),
      ([3、正在承担的与本项目相关的科研项目情况（申请人和主要参与者正在承担的与本项目相关的科研项目情况，包括国家自然科学基金的项目和国家其他科技计划项目，要注明项目的资助机构、项目类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等）], "active_projects", 57.2pt),
      (if m == "c" { [4、完成省自然科学基金项目情况（对申请人负责的前一个已资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500字）和相关成果详细目录）。] } else { [4、完成省自然科学基金项目情况（对申请人负责的前一个已资助期满的科学基金项目（项目名称及批准号）完成情况、后续研究进展及与本申请项目的关系加以详细说明。另附该项目的研究工作总结摘要（限500字）和相关成果详细目录）] }, "completed_projects", 123pt),
    ))
  } else {
    top-label([（一）立项依据(研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景)], bold: false)
    frame(body-intro)
    top-label(if m == "a" { [（二）主要学术成绩、创新点及其科学意义(着重阐述近5年来在基础研究方面所取得的学术成绩、创新点、研究价值和科学意义等)] } else { [（二）主要学术成绩、创新点及其科学意义(着重阐述所取得的研究成果的创新性和科学价值)] })
    frame(slot("achievements"))
    top-label(if m == "a" { [（三）拟开展的研究工作（着重阐述拟开展的研究工作的创新性构思,主要研究方向和初步研究方案等，请简要阐述)] } else { [（三）拟开展的研究工作（着重阐述拟开展的研究工作的科学意义和创新性，技术路线、研究方案等的可行性)] })
    frame(slot("research"))
    top-label([（四）工作条件(包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、国家重点实验室和部门重点实验室等研究基地的计划与落实情况)])
    frame(slot("conditions"))
    top-label([（五）预期取得的标志性成果（“前沿导向的基础研究”项目主要阐述在哪些重要前沿领域针对哪些科学问题在理论、方法等方面预期取得的进展性、突破性或原创性成果。“应用导向的基础研究”项目主要阐述解决哪些技术瓶颈背后的哪些重大科学问题，促使基础研究成果走向应用，对解决我省发展需求做出贡献的核心关键成果）], size: 14pt)
    frame(slot("outcomes"), empty-height: 93.75pt)
    top-label([（六）承担的与本项目相关的科研项目情况(申请人承担的与本项目相关的科研项目情况，包括国家和省自然科学基金的项目和其他科技计划项目，要注明项目的资助机构、项日类别、批准号、项目名称、获资助金额、起止年月、与本项目的关系及负责的内容等)#if m == "b" { [;] }], size: 14pt)
    frame(slot("active_projects"), empty-height: 93.75pt)
  }
  top-label(if talent { [（七）其他需要说明的问题] } else { [（四）其他需要说明的问题] }, indent: 10.5pt)
  let common = (
    ([1、申请人同年申请不同类型的国家/省自然科学基金项目情况(列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系)#if talent { [。] }], "concurrent_applications", if talent { 66.75pt } else { 111.8pt }),
    ([2、申请人是否存在同年申请或者参与省自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。], "institution_application", 100pt),
    ([3、申请人是否存在与正在承担的省自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。], "institution_active", 120.2pt),
  )
  let more = if talent { (([4、其他。], "other", 90pt),) } else { (
    ([4、申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。], "title_discrepancy", 118.8pt),
    ([5、申请人在撰写本申请书时使用生成式人工智能的情况，请详细说明申请书中使用的位置和内容。], "ai_disclosure", 90pt),
    ([6、其他], "other", 150pt),
  ) }
  prompt-frame(common + more)
  if not talent and (has("achievements") or has("outcomes")) {block(width:100%,oni-export-notice("The academic achievements and outcomes fields belong to talent project categories A or B. Select A or B to export them.","主要学术成绩和标志性成果栏目属于人才类项目，请选择 A 类或 B 类导出。","主要學術成績和標誌性成果欄目屬於人才類專案，請選擇 A 類或 B 類匯出。"))}
}
