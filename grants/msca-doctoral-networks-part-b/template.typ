#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let legacy-part = meta.at("document_part", default: "")
  let part = meta.at("part", default: "")
  if part == "" { part = if legacy-part == "part-b1" { "b1" } else if legacy-part == "part-b2" { "b2" } else if legacy-part == "draft" { "draft" } else { "b1" } }
  let mode = meta.at("mode", default: "DN")
  let imported-call = meta.at("call_id", default: "")
  let call = meta.at("call", default: "")
  if call == "" { call = if imported-call != "" { imported-call } else { "HORIZON-MSCA-2026-DN-01-01" } }
  let acronym = meta.at("acronym", default: "")
  let title = meta.at("title", default: "")
  let proposal = if acronym != "" { acronym } else { title }
  let margin = if meta.at("margins", default: "sample") == "minimum" { 15mm } else { 25mm }
  let offset = if part == "b2" { int(meta.at("b1_pages", default: 0)) } else { 0 }
  let add = if part == "b1" { int(meta.at("b2_pages", default: 0)) } else { 0 }
  let base-aliases = ("organisations": ("participants",), "nonacademic-organisations": ("nonacademic",), "excellence-objectives": ("objectives",), "excellence-methodology": ("methods",), "excellence-training": ("training",), "excellence-supervision": ("supervision",), "impact-structuring": ("structuring",), "impact-careers": ("careers",), "impact-dissemination": ("dissemination",), "impact-magnitude": ("impact",), "implementation-workplan": ("work-plan",), "implementation-participants": ("capacity",), "dc-table": ("doctoral-candidates",), "project-risks": ("risks",), "environmental": ("environment",),)
  // Imported document_part disambiguates the old B2 organisations slot from the B1 list.
  let src(k) = {
    let keys = if legacy-part != "" and k == "organisations" { ("participants",) }
      else if legacy-part != "" and k == "participating-organisations" { ("participating-organisations", "organisations") }
      else { (k,) + base-aliases.at(k, default: ()) }
    let unique = keys.map(key => slots.at(key, default: none)).filter(v => v not in (none, "", [], [ ])).dedup()
    if unique.len() == 0 { none } else { unique.join(parbreak()) }
  }
  let present(k) = src(k) not in (none, "", [], [ ])
  let manual-reference()=if slots.at("bib_manual",default:none)!=none{footnote(slots.bib_manual)}
  let callname = if call == "HORIZON-RAISE-2026-01-MSCA" { "RAISE Doctoral Networks" } else { "MSCA Doctoral Networks" }
  let put(k, parent: 1) = if present(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title })
  set page(paper: "a4", margin: margin, numbering: none,
    header: {
      set text(size: 8pt)
      grid(columns: (1fr, auto), column-gutter: 8pt,
        [Call: #call — #callname],
        if acronym != "" { [#acronym — #mode] } else { [#mode] },
      )
    },
    footer: context {
      let n = counter(page).get().first() + offset
      let total = counter(page).final().first() + offset + add
      block(width: 100%, fill: luma(215), stroke: 0.5pt, inset: 2pt,
        align(center, text(size: 8.5pt, [Part B - Page #n of #total])))
    },
  )
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 5pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))): set text(weight: "regular", style: "italic")
  show link: set text(fill: black)
  set table(align: left + top, stroke: 0.45pt + luma(100), inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 11pt, hyphenate: true)
  show table.cell: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.caption: set text(size: 11pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 8pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let h1(s) = heading(numbering: none, outlined: true, level: 1, s)
  let h2(s) = heading(numbering: none, outlined: false, level: 2, s)
  let h3(s) = heading(numbering: none, outlined: false, level: 3, s)
  let chapter(s, key) = { h2(s); put(key, parent: 2) }
  let required(s, key) = { h3(s); put(key, parent: 3) }
  let gridform(fields, cols: auto, rows: 2, rotate-cols: ()) = {
    let widths = if cols == auto { fields.len() * (1fr,) } else { cols }
    table(columns: widths,
      table.header(..fields.enumerate().map(((i, x)) => table.cell(
        fill: rgb("#dedcc6"),
        align: if i in rotate-cols { center + horizon } else { left + top },
        if i in rotate-cols { rotate(-90deg, reflow: true, text(weight: "bold", x)) } else { text(weight: "bold", x) },
      ))),
      ..(fields.len() * rows * ([ ],)),
    )
    parbreak()
  }
  let data(key, fields, cols: auto, rows: 2, rotate-cols: ()) = if present(key) { put(key) } else { gridform(fields, cols: cols, rows: rows, rotate-cols: rotate-cols) }
  let form-title(it) = block(sticky: true, width: 100%, above: 8pt, below: 5pt, text(weight: "bold", it))
  let cover(which) = {
    align(center, {
      set text(size: 14pt)
      v(100pt - margin)
      text(weight: "bold", which)
      v(16mm)
      [MARIE SKŁODOWSKA-CURIE ACTIONS]
      v(10.3mm)
      text(weight: "bold", [Doctoral Networks (DN) \ Call: #call])
      v(21.8mm)
      [PART B]
      v(16mm)
      proposal
      v(37.4mm)
      text(size: 11pt, weight: "bold", [This proposal is to be evaluated as: \ #mode])
    })
  }
  let omissions() = {
    let notices = (
      (part=="b2", ("abstract",), ("Abstract — Part B1", "摘要－B1", "摘要－B1", "Résumé — Part B1"), false),
      (part=="b2", ("acknowledgements",), ("Acknowledgements — Part B1", "致谢－B1", "致謝－B1", "Remerciements — Part B1"), true),
      (part=="b2" or mode=="DN", ("joint-supervision",), ("Joint supervision — Part B1, DN-ID or DN-JD", "联合指导－B1，产业博士或联合博士", "聯合指導－B1，產業博士或聯合博士", "Supervision conjointe — Part B1, DN-ID ou DN-JD"), false),
      (part=="b2" or mode!="DN-JD", ("joint-procedures",), ("Joint admission and assessment — Part B1, DN-JD", "联合培养程序－B1，联合博士", "聯合培養程序－B1，聯合博士", "Admission et évaluation conjointes — Part B1, DN-JD"), false),
      (part=="b1", ("recruitment","network","supervisory-board","environmental","environment","other"), ("Network and operations — Part B2", "网络及实施－B2", "網絡及實施－B2", "Réseau et fonctionnement — Part B2"), false),
      (part=="b1", ("participating-organisations",), ("Participating organisations — Part B2", "参与机构－B2", "參與機構－B2", "Organismes participants — Part B2"), true),
      (part=="b1" or mode!="DN-JD", ("pre-agreement",), ("Pre-agreement letters — Part B2, DN-JD", "预协议－B2，联合博士", "預協議－B2，聯合博士", "Lettres de préaccord — Part B2, DN-JD"), true),
      (part=="b1" or call!="HORIZON-RAISE-2026-01-MSCA", ("raise-scope",), ("RAISE DN — Part B2, HORIZON-RAISE-2026-01-MSCA", "RAISE DN－B2，征集 HORIZON-RAISE-2026-01-MSCA", "RAISE DN－B2，徵集 HORIZON-RAISE-2026-01-MSCA", "RAISE DN — Part B2, HORIZON-RAISE-2026-01-MSCA"), false),
    )
    let li = if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){2}else{(zh:1,fr:3).at(meta.lang_code,default:0)}
    let intro = ("Content entered for another form is not included in this export. Choose ", "当前导出件不包含已填写的其他栏目。请切换：", "目前匯出稿未包含已填寫的其他欄目。請切換：", "Le contenu saisi pour un autre formulaire ne figure pas dans cet export. Choisissez ").at(li)
    for (skip, keys, labels, private) in notices {
      if skip and (not private or not meta.is_blind) and keys.any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
        block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(intro+labels.at(li)))
      }
    }
  }
  let b1 = {
    cover("START PAGE")
    pagebreak()
    text(weight: "bold", [TABLE OF CONTENTS])
    outline(title: none, depth: 1, indent: 0pt)
    pagebreak()
    text(weight: "bold", [LIST OF PARTICIPATING ORGANISATIONS])
    parbreak()
    text(size: 11pt, "#@APP-FORM-HEMSCADN@#")
    parbreak()
    data("organisations", ([Consortium member], [Legal entity short name], [Academic (tick)], [Non-academic (tick)], [Awards doctorate (tick)], [Country], [Department / laboratory], [Person in charge], [Role or link to beneficiary]), cols: (1.3fr, 1fr, 0.52fr, 0.52fr, 0.52fr, 0.95fr, 1.25fr, 1.25fr, 1.2fr), rows: 3, rotate-cols: (2, 3, 4))
    pagebreak()
    form-title([Data for non-academic beneficiaries])
    data("nonacademic-organisations", ([Name], [Location], [Type of R&D], [Full-time employees], [Employees in R&D], [Web site], [Annual turnover (EUR)], [Enterprise], [SME]), cols: (0.7fr, 1fr, 0.9fr, 1.15fr, 1.15fr, 0.75fr, 1.05fr, 1.2fr, 1fr), rows: 2)
    form-title([Declarations])
    data("declarations", ([Name (institution / individual)], [Nature of inter-relationship]), cols: (1fr, 2fr), rows: 2)
    pagebreak()
    h1("1. Excellence")
    text(size: 11pt, "#@REL-EVA-RE@#")
    h2([1.1 Quality and pertinence of the project’s research and innovation objectives (and the extent to which they are ambitious, and go beyond the state of the art)])
    h3([Introduction, objectives and overview of the overall research programme])
    put("abstract", parent: 3)
    put("excellence-objectives", parent: 3)
    put("body", parent: 3)
    required([Individual Doctoral Candidate (DC) research projects], "dc-projects")
    required([Pertinence and innovative aspects of the research programme], "innovation")
    h2([1.2 Soundness of the proposed methodology (including interdisciplinary approaches, consideration of the gender dimension and other diversity aspects if relevant for the research project, and the quality and appropriateness of open science practices)])
    required([Overall methodology], "excellence-methodology")
    required([Integration of methods and disciplines to pursue the objectives], "method-integration")
    required([Gender dimension and other diversity aspects], "method-diversity")
    required([Open science practices], "open-science")
    h2([1.3 Quality and credibility of the training programme (including transferable skills, inter/multidisciplinary, inter-sectoral and gender as well as other diversity aspects)])
    required([Overview and content structure of the doctoral training programme], "excellence-training")
    form-title([Table 1   Main Network-Wide Training Events, Conferences and Contribution of Beneficiaries])
    data("training-events", ([No.], [Main training events & conferences], [ECTS (if any)], [Lead institution], [Action month]), cols: (0.45fr, 2.5fr, 0.8fr, 1fr, 1fr), rows: 3)
    h2([1.4 Quality of the supervision (including mandatory joint supervision for industrial and joint doctorate projects)])
    required([Qualifications and supervision experience of supervisors], "excellence-supervision")
    required([Quality of supervision for DN], "supervision-quality")
    if mode != "DN" { required([Quality of mandatory joint supervision arrangements], "joint-supervision") }
    h1("2. Impact")
    h2([2.1 Contribution to structuring doctoral training at the European level and to strengthening European innovation capacity, including the potential for:])
    required([Meaningful contribution of the non-academic sector to doctoral training], "impact-structuring")
    required([Developing sustainable elements of doctoral programmes after the end of the DN funding], "impact-sustainability")
    chapter([2.2 Credibility of the measures to enhance the career perspectives and employability of researchers and contribution to their skills development], "impact-careers")
    h2([2.3 Suitability and quality of the measures to maximise expected outcomes and impacts, as set out in the dissemination and exploitation plan, including communication activities])
    required([Plan for the dissemination and exploitation activities, including communication activities], "impact-dissemination")
    required([Strategy for the management of intellectual property, foreseen protection measures], "impact-ip")
    h2([2.4 The magnitude and importance of the project’s contribution to the expected scientific, societal and economic impacts (project’s pathways towards impact)])
    required([Expected scientific impact(s)], "impact-magnitude")
    required([Expected economic/technological impact(s)], "impact-economic")
    required([Expected societal impact(s)], "impact-societal")
    h1("3. Quality and Efficiency of the Implementation")
    chapter([3.1 Quality and effectiveness of the work plan, assessment of risks and appropriateness of the effort assigned to work packages], "implementation-workplan")
    form-title([Table 3.1a   Description of Work Packages])
    if present("work-packages") { put("work-packages") } else {
      table(columns: (1fr, 2fr, 1.4fr),
        table.header(text(weight: "bold", [WP number]), text(weight: "bold", [WP title]), text(weight: "bold", [Start month – end month])),
        text(weight: "bold", [Lead participant]), table.cell(colspan: 2, [ ]),
        text(weight: "bold", [Participants]), table.cell(colspan: 2, [ ]),
        text(weight: "bold", [DCs involved]), table.cell(colspan: 2, [ ]),
        table.cell(colspan: 3, text(weight: "bold", [Objectives])),
        table.cell(colspan: 3, text(weight: "bold", [Description of Work and Role of Specific Beneficiaries / Associated Partners])),
        table.cell(colspan: 3, [ ]),
      )
      parbreak()
    }
    form-title([Table 3.1b   Deliverables List])
    if present("deliverables") { put("deliverables") } else {
      let fields = ([Number], [Title], [Short description], [WP no.], [Lead beneficiary], [Type], [Dissemination level], [Due month])
      let widths = (0.8fr, 0.85fr, 1.35fr, 0.6fr, 1.25fr, 0.72fr, 1.6fr, 0.75fr)
      form-title([Scientific deliverables])
      gridform(fields, cols: widths)
      form-title([Management, training, recruitment and dissemination deliverables])
      gridform(fields, cols: widths)
    }
    form-title([Table 3.1c   Milestones List])
    data("milestones", ([Number], [Title], [Related WPs], [Lead beneficiary], [Due date], [Means of verification]))
    form-title([Table 3.1d   DC Table])
    data("dc-table", ([DC no.], [Recruiting participant], [PhD awarding entity], [Start month], [Duration (months)], [Secondments (months)], [Non-academic sector (months)]))
    form-title([Table 3.1e   Project Risks])
    data("project-risks", ([Description of risk], [Likelihood], [Severity], [Work packages], [Proposed mitigation]), cols: (1.4fr, 1fr, 1fr, 1fr, 1.4fr))
    if mode == "DN-JD" { required([Joint admission, selection, supervision, monitoring and assessment procedures], "joint-procedures") }
    h2([3.2 Quality, capacity and role of each participant, including hosting arrangements and extent to which the consortium as a whole brings together the necessary expertise])
    required([Appropriateness of the infrastructure and capacity of each participating organisation], "implementation-participants")
    required([Consortium composition and participating organisations’ complementarities], "consortium-composition")
    required([Role of associated partners to the programme], "partner-roles")
    if present("third-country-funding") { required([Funding of non-associated third countries], "third-country-funding") }
    if not meta.at("is_blind", default: false) { put("acknowledgements") }
    put("appendix")
    // Official references are notes, not a separate bibliography.
    manual-reference()
    omissions()
  }
  let b2 = {
    h1("4. Recruitment strategy (including how the project will strive to adhere to the Code of Conduct for the recruitment of researchers)")
    put("recruitment")
    if part == "b2" { put("body") }
    h1("5. Network organisation")
    put("network")
    h1("6. Supervisory board")
    data("supervisory-board", ([Doctoral candidate], [Main supervisor], [Gender], [Co-supervisor], [Gender]), cols: (1.2fr, 1.4fr, 0.7fr, 1.4fr, 0.7fr))
    h1("7. Environmental aspects in light of the MSCA Green Charter")
    put("environmental")
    h1("8. Participating Organisations")
    if present("participating-organisations") { put("participating-organisations") } else {
      let common = ([Key Persons and Expertise], [Key Research Facilities, Infrastructure and Equipment], [Previous and Current Involvement in Research and Training Programmes], [Relevant Publications / Datasets / Software / Innovations / Other Achievements])
      let entities = (
        (name: [Beneficiary legal name], fields: ([General description], [Role and Commitment of key persons (including supervisors)], [Key Research Facilities, Infrastructure and Equipment], [Status of Research Premises], [Previous Involvement in Research and Training Programmes, including H2020 ITN], [Current Involvement in Research and Training Programmes, including H2020 ITN], [Relevant Publications / Datasets / Software / Innovations / Other Achievements])),
        (name: [Associated partner legal name], fields: ([General description],) + common),
        (name: [Associated partner linked to a beneficiary legal name], fields: ([General description and link to the concerned beneficiary],) + common),
      )
      for entity in entities {
        form-title(entity.name)
        table(columns: (1.2fr, 2fr), stroke: 0.45pt,
          ..entity.fields.map(x => (text(weight: "bold", x), [ ])).flatten())
        parbreak()
      }
    }
    if mode == "DN-JD" { h1("9. Letters of pre-agreement (for DN-JD)"); put("pre-agreement") }
    if present("other") { put("other") }
    h1("10. Declaration on the use of AI")
    put("ai-declaration")
    if call == "HORIZON-RAISE-2026-01-MSCA" { h1("11. RAISE DN"); put("raise-scope") }
    if part == "b2" {
      put("appendix")
      manual-reference()
    }
    if part == "b2" { omissions() }
    pagebreak()
    cover("END PAGE")
  }
  if part == "b1" { b1 }
  else if part == "b2" { b2 }
  else { b1; pagebreak(); b2 }

}
