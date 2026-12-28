#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if code=="fr" {if en.starts-with("Training expectations") {"Les attentes en matière de formation sont une pièce jointe des IRSC. Sélectionnez CIHR et « Training expectations (CIHR) » pour les exporter."} else {"Les contributions, l’expérience et les circonstances particulières relèvent des pièces jointes du CRSH. Sélectionnez SSHRC et la pièce jointe appropriée pour les exporter."}} else if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  show: oni-figures
  // Earlier and alternate draft section names share one official destination.
  let aliases = ("background": ("context",), "methods": ("methodology",), "significance": ("contribution",),)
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
  let legacy-part = meta.at("document_part", default: "")
  let agency = if legacy-part != "" { "sshrc" } else { meta.at("agency", default: "nserc") }
  let cihr = agency == "cihr"
  let nserc = agency == "nserc"
  let sshrc = agency == "sshrc"
  let selected = if legacy-part != "" { legacy-part } else { meta.at("attachment", default: "draft") }
  let fr = meta.at("document_language", default: "en") == "fr" or meta.at("lang", default: "en").starts-with("fr")
  let translate(en, french) = if fr { french } else { en }
  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let has-proposal = ("abstract", "study-stage", "background", "objectives", "methods", "body", "significance").any(present)
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let heading1(name) = heading(numbering: none, level: 1, outlined: false, name)
  let section(k, name) = if present(k) {
    heading(numbering: none, level: 2, outlined: false, name)
    src(k)
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title }, author: if author == "" { () } else { (author,) })
  set page(
    paper: "us-letter",
    margin: 2cm,
    numbering: none,
    header: if nserc and author != "" { align(right, text(size: 12pt, author)) } else { none },
    footer: if nserc { context if counter(page).final().first() > 1 { align(center, text(size: 12pt, counter(page).display())) } } else { none },
  )
  set text(font: latin-serif, size: 12pt, fill: black, lang: if fr { "fr" } else { "en" }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 3pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  // External linked content is not reviewed; DOI text remains visible.
  show link: it => it.body
  set table(inset: (x: 4pt, y: 4pt), align: left + top)
  show table.cell: set par(leading: 3pt, spacing: 3pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt)
  show footnote.entry: set text(size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  let proposal = {
    heading1(if nserc { translate([Outline of proposed research], [Résumé de la recherche proposée]) } else if sshrc { translate([Research proposal], [Proposition de recherche]) } else { translate([Research project summary], [Résumé du projet de recherche]) })
    if title != "" {
      text(weight: "bold", title)
      parbreak()
    }
    if present("abstract") { src("abstract") }
    section("study-stage", translate([Stage of study and project], [Étape des études et du projet]))
    section("background", translate([Background], [Contexte]))
    section("objectives", translate([Objectives and hypotheses], [Objectifs et hypothèses]))
    section("methods", translate([Methods], [Méthodologie]))
    if present("body") { src("body") }
    section("significance", translate([Significance], [Importance de la recherche]))
    if present("acknowledgements") and not meta.at("is_blind", default: false) { parbreak(); src("acknowledgements") }
    if present("appendix") { parbreak(); src("appendix") }
  }
  let references = {
    if sshrc {
      heading1(translate([Bibliography and citations], [Bibliographie et citations]))
      if present("bibliography-extra") {
        heading(level: 2, outlined: false, translate([Bibliography], [Bibliographie]))
        src("bibliography-extra")
      }
      if bib {
        heading(level: 2, outlined: false, translate([Works cited], [Ouvrages cités]))
        render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt)
      }
    } else {
      heading1(translate([Bibliography], [Bibliographie]))
      if present("bibliography-extra") { src("bibliography-extra") }
      if bib { render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt) }
    }
  }
  let training = {
    heading1(translate([Training expectations], [Attentes en matière de formation]))
    if present("training-expectations") { src("training-expectations") }
  }
  let eligibility = {
    heading1(translate([Justification for eligibility of proposed research], [Justification de l’admissibilité de la recherche proposée]))
    if present("research-eligibility") { src("research-eligibility") }
  }
  let contributions = {
    heading1(translate([Research contributions, relevant experience and activities], [Contributions à la recherche, expérience et activités pertinentes]))
    section("research-contributions", translate([Part I — Research contributions], [Partie I — Contributions à la recherche]))
    if present("experience") or present("activities") {
      heading(numbering: none, level: 2, outlined: false, translate([Part II — Applicant’s statement], [Partie II — Déclaration de la personne candidate]))
      if present("experience") {
        heading(numbering: none, level: 3, outlined: false, translate([Relevant experience], [Expérience pertinente]))
        src("experience")
      }
      if present("activities") {
        heading(numbering: none, level: 3, outlined: false, translate([Relevant activities], [Activités pertinentes]))
        src("activities")
      }
    }
  }
  let inclusions = {
    heading1(translate([Allowable inclusions], [Circonstances particulières]))
    if present("inclusions") { src("inclusions") }
  }
  let summary = {
    proposal
    // CIHR includes references in the proposal page limit, not a separate file.
    if cihr and (bib or present("bibliography-extra")) { references }
  }
  if selected == "draft" {
    summary
    if not cihr and (bib or present("bibliography-extra")) { pagebreak(weak: true); references }
    if cihr and present("training-expectations") { pagebreak(weak: true); training }
    if sshrc and (present("research-contributions") or present("experience") or present("activities")) { pagebreak(weak: true); contributions }
    if sshrc and present("inclusions") { pagebreak(weak: true); inclusions }
    if nserc and present("research-eligibility") { pagebreak(weak: true); eligibility }
  } else if selected == "proposal" { summary }
  else if selected == "references" { references }
  else if selected == "contributions" { contributions }
  else if selected == "inclusions" { inclusions }
  else if selected == "training" {
    training
  }
  else if selected == "eligibility" {
    eligibility
  }
  if meta.at("attachment", default: "draft") in ("proposal", "training", "eligibility", "contributions", "inclusions",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-CA")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「書目（NSERC、SSHRC）」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“书目（NSERC、SSHRC）”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography (NSERC / SSHRC) » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography (NSERC / SSHRC)」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography (NSERC / SSHRC)” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if selected=="draft" and not cihr and present("training-expectations") {block(width:100%,oni-export-notice("Training expectations are a CIHR attachment. Select CIHR and “Training expectations (CIHR)” to export them.","培训期望属于 CIHR 附件，请选择 CIHR 和“培训期望（CIHR）”导出。","培訓期望屬於 CIHR 附件，請選擇 CIHR 和「培訓期望（CIHR）」匯出。"))}

  if selected=="draft" and not sshrc and ("research-contributions","experience","activities","inclusions").any(present) {block(width:100%,oni-export-notice("Research contributions, experience and allowable inclusions belong to SSHRC attachments. Select SSHRC and the corresponding attachment to export them.","科研成果、经历和特殊情况属于 SSHRC 附件。请选择 SSHRC 和相应附件导出。","科研成果、經歷和特殊情況屬於 SSHRC 附件。請選擇 SSHRC 和相應附件匯出。"))}

}
