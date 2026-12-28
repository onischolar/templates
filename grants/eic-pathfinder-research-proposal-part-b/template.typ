#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let stage = meta.at("stage", default: "open-full")
  let short = stage == "open-short"
  let challenge = stage == "challenge"
  let title = meta.at("title", default: "")
  let call-id = meta.at("call_identifier", default: "")
  let call-name = meta.at("call_name", default: "")
  let call = if call-id != "" { call-id } else if challenge { "HORIZON-EIC-2027-PATHFINDERCHALLENGES" } else { "HORIZON-EIC-2027-PATHFINDEROPEN-two-stage" }
  let version = if short { "HE EIC Pathfinder Open 1st stage: V5.1 – 15.11.2025" } else if challenge { "HE EIC Pathfinder Challenges: V4.2 – 17.06.2026" } else { "HE EIC Pathfinder Open: V7.2 – 15.11.2026" }
  let pagelimit = if short { 10 } else if challenge { 30 } else { 23 }
  // Earlier and alternate draft section names share one official destination.
  let base-aliases = ("consortium": ("participants",), "methodology": ("interdisciplinarity",), "potential-impact": ("impact",), "innovation-potential": ("innovation",), "work-plan": ("implementation",), "wp-description": ("work-packages",),)
  let aliases = if challenge { base-aliases + ("plausibility": ("interdisciplinarity",)) } else { base-aliases + ("transformative-effects": ("impact",), "disruptive-innovation": ("innovation",)) }
  let src(k) = {
    let values = ((k,) + aliases.at(k, default: ())).map(key => slots.at(key, default: none))
    let unique = ()
    for value in values {
      if value not in (none, "", [], [ ]) and not unique.contains(value) {
        unique.push(value)
      }
    }
    if unique.len() == 0 { none } else { unique.join(parbreak()) }
  }
  let has(k) = src(k) not in (none, "", [], [ ])
  let bib = has("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let put(k, parent: 2) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title })
  set page(paper: "a4", margin: 15mm, numbering: none,
    header: {
      set text(font: latin-sans, size: 8pt)
      if challenge {
        block(width: 100%, {
          [Call: #call#if call-name != "" { [ — #call-name] }]
          align(right, text(fill: luma(100), [EU Grants: Application form (#version)]))
        })
      } else {
        grid(columns: (auto, 1fr), column-gutter: 5pt,
          [Call: #call], align(right, text(fill: luma(100), [EU Grants: Application form (#version)])))
      }
    },
    footer: context {
      block(width: 100%, fill: luma(215), stroke: 0.5pt, inset: 4pt,
        align(center, text(font: latin-sans, size: 8pt, [Part B - Page #counter(page).display() of #pagelimit])))
    },
  )
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 5pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  set table(stroke: 0.5pt, align: left + top, inset: (x: 3pt, y: 4pt))
  show table.cell: set text(size: 11pt, hyphenate: true)
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let major(n, name) = heading(level: 1, [#n#h(18pt)#name])
  let section(n, name, key) = {
    heading(level: 2, [#n#h(if short { 4pt } else { 13pt })#name])
    put(key)
  }
  let field-head(label) = block(width: 100%, sticky: true, above: 9pt, below: 5pt, text(weight: "bold", label))
  let form(label, key, cols, heads, rows: 2) = if has(key) or meta.at("form_tables", default: true) {
    field-head(label)
    if has(key) { put(key) }
    else {
      block(breakable: false, table(columns: cols, table.header(..heads.map(h => text(weight: "bold", h))),
        ..(cols.len() * rows * ([ ],))))
      parbreak()
    }
  }
  if challenge { v(45pt) }
  align(center, text(size: 20pt, weight: "bold", [Proposal template Part B: technical description]))
  block(width: 100%, stroke: 0.5pt, inset: (x: 5pt, y: 3pt),
    align(center, text(size: 14pt, weight: "bold", smallcaps(title))))
  major("1.", "Excellence")
  if short {
    section("1.1", "Vision of radically new technology and the potential solutions it would enable in the long term", "vision")
    put("abstract")
    put("body")
    section("1.2", "Science-towards-technology breakthrough", "breakthrough")
    section("1.3", "Objectives", "objectives")
    major("2.", "Impact")
    section("2.1", "Long-term global problem", "global-problem")
    section("2.2", "Potential of the envisioned technology to contribute to the solution of the global problem.", "global-solution")
  } else if challenge {
    section("1.1", "Objectives and relevance to the Challenge", "challenge-objectives")
    put("abstract")
    put("body")
    section("1.2", "Novelty", "novelty")
    section("1.3", "Plausibility of the methodology", "plausibility")
    major("2.", "Impact")
    section("2.1", "Potential Impact", "potential-impact")
    section("2.2", "Innovation potential", "innovation-potential")
    section("2.3", "Communication and Dissemination", "communication")
  } else {
    section("1.1", "Long-term vision", "vision")
    put("abstract")
    put("body")
    section("1.2", "Science-towards-technology breakthrough", "breakthrough")
    section("1.3", "Objectives", "objectives")
    section("1.4", "Research approach and methodology", "methodology")
    major("2.", "Impact")
    section("2.1", "Transformative effects", "transformative-effects")
    section("2.2", "Communication and dissemination", "communication")
    section("2.3", "Potential for generating disruptive innovations", "disruptive-innovation")
    section("2.4", "Involving and empowering key actors", "key-actors")
  }
  if not short {
    major("3.", "Quality and efficiency of the implementation")
    section("3.1", "Work plan and allocation of resources", "work-plan")
    if challenge {
      section("3.2", "Quality of the applicant/consortium", "consortium")
    } else {
      section("3.2", "Allocation of resources", "allocation")
      section("3.3", "Quality of the consortium", "consortium")
    }
    if meta.at("form_tables", default: true) or ("wp-list", "wp-description", "deliverables", "milestones", "risks", "staff-effort", "subcontracting", "purchase-costs").any(has) {
      field-head([Tables for section 3.1])
    }
    form([Table 3.1a: List of work packages], "wp-list", (0.65fr,1.2fr,0.85fr,1.1fr,1.15fr,1fr,0.7fr,0.7fr),
      ([Work package No], [Work package title], [Lead participant No], [Lead participant short name], [WP leader name], [WP leader gender], [Start month], [End month]))
    if has("wp-description") or meta.at("form_tables", default: true) {
      field-head([Table 3.1b: Work package description])
      if has("wp-description") { put("wp-description") }
      else {
        table(columns: (1fr, 2fr), table.header([*Work package number*], [*Work package title*]),
          [ ], [ ],
          table.cell(colspan: 2, [*Objectives*]), table.cell(colspan: 2, [ ]),
          table.cell(colspan: 2, [*Description of work*]), table.cell(colspan: 2, [ ]))
      }
    }
    form([Table 3.1c: List of Deliverables], "deliverables", (0.65fr,1.1fr,1.8fr,0.6fr,1fr,0.65fr,0.8fr,0.8fr),
      ([Number], [Deliverable name], [Short description], [WP No], [Lead participant], [Type], [Dissemination level], [Delivery month]))
    form([Table 3.1d: List of milestones], "milestones", (0.8fr,1.2fr,1fr,1fr,1.5fr),
      ([Milestone number], [Milestone name], [Related work packages], [Due month], [Means of verification]))
    form([Table 3.1e: Critical risks for implementation], "risks", (1.8fr,1fr,1.8fr),
      ([Risk description (likelihood, severity)], [Work packages], [Risk-mitigation measures]))
    if has("staff-effort") or meta.at("form_tables", default: true) {
      field-head([Table 3.1f: Summary of staff effort])
      if has("staff-effort") { put("staff-effort") }
      else {
        block(breakable: false, table(columns: (1.7fr,1fr,1fr,1fr,1.6fr),
          table.header([*Participant number / short name*], [*WPn*], [*WPn+1*], [*WPn+2*], [*Total person-months*]),
          [ ], [ ], [ ], [ ], [ ],
          [ ], [ ], [ ], [ ], [ ],
          [*Total person-months*], [ ], [ ], [ ], [ ]))
      }
    }
    form([Table 3.1g: Subcontracting costs items], "subcontracting", (1fr,0.8fr,2fr),
      ([Participant / subcontracting], [Cost (€)], [Tasks and justification]), rows: 1)
    form([Table 3.1h: Purchase costs items], "purchase-costs", (1fr,0.8fr,2fr),
      ([Participant / equipment], [Cost (€)], [Justification]), rows: 1)
  }
  put("appendix", parent: 1)
  if bib {
    heading(level: 1, "References")
    render-bib(slots.bibliography, size: 11pt, leading: 2pt, entry-spacing: 3pt)
  }
  if (not short) and ("global-problem","global-solution",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "全球問題與解決方案屬於Open首輪短提案。請選擇該階段檢視。" }
      else if code=="zh" { "全球问题与解决方案属于Open首轮短提案。请选择该阶段查看。" }
      else if code=="ja" { "The global problem and solution fields belong to Open stage 1. Select that stage to review them." }
      else if code=="de" { "The global problem and solution fields belong to Open stage 1. Select that stage to review them." }
      else { "The global problem and solution fields belong to Open stage 1. Select that stage to review them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (not challenge) and ("challenge-objectives","novelty","plausibility","potential-impact","innovation-potential",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "挑戰主題欄目未列入當前Open申請稿。請選擇“Challenges”檢視。" }
      else if code=="zh" { "挑战主题栏目未列入当前Open申请稿。请选择“Challenges”查看。" }
      else if code=="ja" { "These Challenge fields are not part of the selected Open proposal. Select “Challenges (30 pages)” to review them." }
      else if code=="de" { "These Challenge fields are not part of the selected Open proposal. Select “Challenges (30 pages)” to review them." }
      else { "These Challenge fields are not part of the selected Open proposal. Select “Challenges (30 pages)” to review them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
