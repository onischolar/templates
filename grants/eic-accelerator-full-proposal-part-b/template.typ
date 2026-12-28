#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let legacy-part = meta.at("document_part", default: "")
  let combined = legacy-part == "draft"
  let stage = if legacy-part == "stage2" or combined { "full" } else if legacy-part in ("short", "implementation") { legacy-part } else { meta.at("stage", default: "full") }
  let short = stage == "short"
  let implementation = stage == "implementation"
  let topic = meta.at("topic", default: "open")
  let funding = meta.at("funding", default: "blended")
  let company = meta.at("company", default: "")
  let country = meta.at("country", default: "")
  let title = meta.at("title", default: "")
  // Earlier and alternate draft section names share one official destination.
  let aliases = ("participants": ("company",), "novelty": ("technology",), "ip-strategy": ("ip",), "market": ("opportunity",), "business-model": ("revenue",), "broader-impact": ("impact",), "challenge-impact": ("challenge",), "step-impact": ("step",), "team": ("team-capacity",), "investment": ("finance",), "risk-management": ("risks",),)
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
  let present(k) = src(k) not in (none, "", [], [ ])
  let call = if short { "HORIZON-EIC-2027-ACCELERATOR-01" } else if topic == "open" { "HORIZON-EIC-2027-ACCELERATOROPEN-01" } else { "HORIZON-EIC-2027-ACCELERATORCHALLENGES-01" }
  let version = if short { "V3.0 – 23.10.2026" } else { "V2.2 – 26.10.2026" }
  let pagelimit = if implementation { 10 } else if short { 12 } else { 20 }
  let topics = (
    open: "EIC Accelerator Open",
    ocean: "Advanced in-situ Ocean Observation Technologies for Scalable, High-Resolution Marine Monitoring",
    cities: "Climate-Neutral and Smart Cities",
    fusion: "Alternative Concepts and Key Enabling Technologies for Fusion Power Plants",
    carbon: "Carbon removal and utilisation for climate change mitigation and EU industrial resilience",
  )
  let put(k, parent: 2) = if present(k) {
    set heading(offset: parent)
    show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
    src(k)
    parbreak()
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title })
  set page(paper: "a4", margin: 15mm, numbering: none,
    header: {
      set text(font: latin-sans, size: 7pt)
      grid(columns: (1fr, auto), column-gutter: 8pt,
        [Call: #call],
        if implementation { [EIC Accelerator — Implementation plan] } else { [EU Grants: EIC Accelerator #version] },
      )
    },
    footer: context {
      block(width: 100%, fill: luma(215), stroke: 0.5pt, inset: 2pt,
        align(center, text(font: latin-sans, size: 8.5pt, [#if combined { [Combined working draft] } else if implementation { [Implementation plan] } else { [Part B] } - Page #counter(page).display()#if not combined { [ of #pagelimit] }])))
    },
  )
  // The written instructions prescribe Times-family body text; sample headings are sans serif.
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 5pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 1): set text(font: latin-sans, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: latin-sans, size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  show link: set text(fill: black)
  set table(stroke: 0.45pt + luma(100), align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 11pt, hyphenate: true)
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let major(name) = heading(numbering: none, level: 1, outlined: false, name)
  let section(name, key) = {
    heading(numbering: none, level: 2, outlined: false, if short { emph(name) } else { name })
    put(key)
  }
  let field-head(s) = block(width: 100%, sticky: true, above: 7pt, below: 5pt, text(weight: "bold", s))
  let form(cols, fields, rows: 2) = {
    // The small built-in blank form is one unit; supplied long tables remain pageable.
    block(breakable: false, table(columns: cols,
      table.header(..fields.map(x => table.cell(align: left + top, text(weight: "bold", x)))),
      ..(cols.len() * rows * ([ ],)),
    ))
    parbreak()
  }
  if implementation {
    major("Implementation Plan")
    if title != "" { text(weight: "bold", title); parbreak() }
    put("implementation", parent: 1)
    if not present("implementation") { put("body", parent: 1) }
  } else {
  block(width: 100%, stroke: 0.65pt, inset: 6pt, align(center,
    text(font: latin-sans, size: 14pt, weight: "bold", title)))
  field-head([List of participants])
  if present("participants") { put("participants", parent: 0) } else {
    table(columns: (1.1fr, 2fr, 0.7fr),
      table.header(..([Participant], [Participant organisation name], [Country]).map(x => text(weight: "bold", x))),
      [1 (Coordinator)], company, country,
      [2 Affiliated entity(ies), if any. Please explain link and role.], [ ], [ ],
    )
    parbreak()
  }
  if not short {
    field-head([Which EIC topic do you want to apply for?])
    text(topics.at(topic, default: topics.open))
    parbreak()
    if topic != "open" { put("challenge-alignment", parent: 0) }
    heading(numbering: none, level: 1, outlined: false, text(size: 12pt, "Executive Summary"))
    put("abstract", parent: 1)
  }
  major("1. TECHNOLOGY")
  section(if short { "Novelty and breakthrough nature:" } else { "1.1 Novelty and breakthrough nature" }, "novelty")
  if short { put("abstract", parent: 2) }
  put("body", parent: 2)
  section(if short { "Technology Readiness Level (TRL):" } else { "1.2 Technology maturity – TRL" }, "trl")
  section(if short { "IP Protection and strategy:" } else { "1.3 IP strategy" }, "ip-strategy")
  major("2. MARKET")
  section(if short { "Market opportunity:" } else { "2.1 Market opportunity" }, "market")
  if not short {
    section("2.2 Business and revenue model and growth strategy", "business-model")
    section("2.3 Broader impact", "broader-impact")
    if topic != "open" or (combined and present("challenge-impact")) { section("2.4 Challenge alignment", "challenge-impact") }
    if (topic != "open" or combined) and (meta.at("step_impact", default: false) or present("step-impact")) {
      section("2.5 STEP Impact", "step-impact")
    }
  }
  major("3. TEAM, FINANCIAL NEEDS, IMPLEMENTATION")
  section(if short { "Team capability:" } else { "3.1 Team Capability" }, "team")
  if not short {
    field-head([Team and management description])
    if present("team-table") { put("team-table") } else {
      form((1.15fr, 1fr, 0.7fr, 1fr, 1.4fr, 1.25fr), ([Team member], [Gender], [Founder (Y/N)], [Position / department], [Key competences], [Commitment (1%–100%)]), rows: 3)
    }
    field-head([Governance description])
    if present("governance-table") { put("governance-table") } else {
      block(breakable: false, table(columns: (1.3fr, 2fr, 1fr),
        table.header(text(weight: "bold", [Name]), text(weight: "bold", [Type (founder, investor, other)]), text(weight: "bold", [% fully diluted])),
        [ ], [ ], [ ],
        [ ], [ ], [ ],
        [TOTAL], [ ], [100%],
      ))
      parbreak()
    }
  }
  section(if short { "Risk level of the investment and leverage effect:" } else { "3.2 Risk level of the investment and leverage effect" }, "investment")
  if not short {
    if funding == "grant" { 
      field-head([Commercialisation and scale-up (grant only)])
      put("commercialisation")
    } else {
      field-head([Investment leverage (blended finance or equity only)])
      put("investment-leverage")
    }
    section("3.3 Risk management", "risk-management")
    major("CVs")
    put("team-cvs", parent: 1)
  }
  if not meta.at("is_blind", default: false) { put("acknowledgements", parent: 1) }
  put("appendix", parent: 1)
  if present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0 {
    major("References")
    render-bib(slots.bibliography, size: 11pt, leading: 2pt, entry-spacing: 3pt)
  }
    if combined and present("implementation") {
      pagebreak(weak: true)
      major("Implementation Plan (separate attachment)")
      put("implementation", parent: 1)
    }
  }
  if (topic=="open" and not combined) and ("challenge-alignment","challenge-impact","challenge","step-impact","step",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "挑戰主題或STEP欄目未列入此開放主題稿。請選擇相應挑戰主題檢視。" }
      else if code=="zh" { "挑战主题或STEP栏目未列入此开放主题稿。请选择相应挑战主题查看。" }
      else if code=="ja" { "Challenge/STEP content is not part of this Open proposal. Select the corresponding Challenge topic to include it." }
      else if code=="de" { "Challenge/STEP content is not part of this Open proposal. Select the corresponding Challenge topic to include it." }
      else { "Challenge/STEP content is not part of this Open proposal. Select the corresponding Challenge topic to include it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (funding!="grant") and ("commercialisation",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "僅贈款的產業化欄目未列入此融資型別。請選擇僅贈款檢視。" }
      else if code=="zh" { "仅赠款的产业化栏目未列入此融资类型。请选择仅赠款查看。" }
      else if code=="ja" { "The grant-only commercialisation section is not part of this funding mode. Select Grant only to include it." }
      else if code=="de" { "The grant-only commercialisation section is not part of this funding mode. Select Grant only to include it." }
      else { "The grant-only commercialisation section is not part of this funding mode. Select Grant only to include it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (not implementation and not combined) and ("implementation",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "實施計劃須另交。請在階段選項中選擇“實施計劃（獨立附件）”生成。" }
      else if code=="zh" { "实施计划须另交。请在阶段选项中选择“实施计划（独立附件）”生成。" }
      else if code=="ja" { "The implementation plan is a separate attachment. Select “Implementation plan (10 pages)” in the stage options to create it." }
      else if code=="de" { "The implementation plan is a separate attachment. Select “Implementation plan (10 pages)” in the stage options to create it." }
      else { "The implementation plan is a separate attachment. Select “Implementation plan (10 pages)” in the stage options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
