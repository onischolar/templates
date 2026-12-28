#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("attachment", default: "outline")
  let german = meta.at("document_language", default: "en") == "de" or meta.at("lang", default: "en").starts-with("de")
  let title = meta.at("title", default: "")
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let applicant = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let src(k) = slots.at(k, default: none)
  let has(k) = src(k) not in (none, "", [], [ ])
  let bib = has("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let tr(en, de) = if german { de } else { en }
  let put(k, parent: 1) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  let val(k) = meta.at(k, default: "")
  let size = if mode == "publications" { 10pt } else if mode == "key-publications" { 12pt } else { 11pt }
  set document(title: title)
  set page(paper: "a4", margin: if mode == "publications" { 20mm } else { 25mm },
    numbering: if mode in ("publications", "key-publications") { none } else { "1" }, number-align: center + bottom)
  set text(font: latin-sans, size: size, fill: black, lang: tr("en","de"), top-edge: 1em, bottom-edge: 0pt)
  set par(leading: if mode == "key-publications" { 6pt } else { 3pt }, spacing: 6pt, first-line-indent: 0pt, justify: mode in ("publications", "key-publications"))
  set heading(numbering: none, outlined: false)
  show heading: set text(size: size, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 1): set text(size: if mode == "publications" { 13pt } else { 12pt }, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: size, hyphenate: true)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: size)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let section(name, key) = {
    heading(level: 1, name)
    put(key)
  }
  let optional(name, key) = if has(key) { section(name, key) }
  let label-value(name, key) = if not blind and val(key) != "" {
    text(weight: "bold", name)
    [: ]
    val(key)
    parbreak()
  }
  let pubs-note = tr("* = corresponding author; # = shared first authorship", "* = korrespondierende*r Autor*in; # = geteilte Erstautorenschaften")
  if mode == "outline" {
    align(center, {
      text(size: 14pt, weight: "bold", hyphenate: false, title)
      if applicant != "" { parbreak(); applicant }
    })
    label-value(tr("Academic host","Gastgeber/in"), "host_name")
    label-value(tr("Host institution","Gastinstitution"), "host_institution")
    label-value(tr("Research period","Forschungszeitraum"), "research_period")
    section(tr("Current state of research","Aktueller Stand der Forschung"), "state-of-research")
    put("abstract")
    section(tr("Research questions and significance","Fragestellungen und Bedeutung"), "questions")
    put("body")
    optional(tr("Development relevance","Entwicklungsrelevanz"), "development-relevance")
    section(tr("Scientific methods","Wissenschaftliche Methoden"), "methods")
    optional(tr("Research schedule","Forschungszeitplan"), "timetable")
    if bib {
      heading(level: 1, tr("References","Literaturverzeichnis"))
      render-bib(slots.bibliography, size: 11pt, leading: 3pt, entry-spacing: 3pt)
    }
  } else if mode == "cv" {
    align(center, text(size: 14pt, weight: "bold", tr("Curriculum vitae","Tabellarischer Lebenslauf")))
    if applicant != "" { align(center, applicant) }
    section(tr("Employment and academic appointments","Beruflicher und wissenschaftlicher Werdegang"), "employment")
    section(tr("Education","Ausbildung"), "education")
    optional(tr("Awards and grants","Auszeichnungen und Stipendien"), "awards")
    optional(tr("Research experience","Forschungserfahrung"), "research-experience")
    optional(tr("Other academic activities","Weitere wissenschaftliche Tätigkeiten"), "other-cv")
  } else if mode == "publications" {
    align(center, {
      set par(justify: false)
      text(size: 16pt, weight: "bold", hyphenate: false, [#tr("List of scientific publications by","Liste der wissenschaftlichen Publikationen von") #applicant])
    })
    if not blind and val("academic_profile") != "" {
      align(center, emph([#tr("Academic Online-Profile:","Wissenschaftliche Online-Profile:") #val("academic_profile")]))
    }
    if val("dissertation_publications") != "" {
      emph([#tr("Required information:","Erforderliche Angabe:") *#tr("Publication(s) resulting from the doctoral dissertation:","Aus der Dissertation hervorgegangene Publikation(en):") #val("dissertation_publications")*])
      parbreak()
    }
    emph(pubs-note)
    parbreak()
    section(tr("A) Peer-Reviewed: published or accepted for publishing","A) Peer-Reviewed: veröffentlicht oder angenommen"), "peer-reviewed")
    section(tr("B) Non Peer-Reviewed: published","B) Non Peer-Reviewed: veröffentlicht"), "non-peer-reviewed")
    section(tr([C) Monographs and Edited Volumes],[C) Monographien und Herausgeberschaften]), "monographs")
    section(tr("D) Patents","D) Patente"), "patents")
    section(tr("E) Submitted Manuscripts with Peer-Review","E) Eingereichte Manuskripte mit Peer-Review"), "submitted")
    section(tr("F) Further published contributions to the Scientific Community","F) Weitere publizierte Beiträge zur Wissenschafts-Community"), "other-publications")
  } else {
    align(center, {
      set par(justify: false)
      text(size: 14pt, weight: "bold", hyphenate: false, [#tr("Selected Key Publications of","Ausgewählte Schlüsselpublikationen von") #applicant])
    })
    pubs-note
    parbreak()
    put("key-entries", parent: 0)
  }
  if (mode!="cv") and ("employment","education","awards","research-experience","other-cv",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "學術經歷欄目在學術簡歷附件中，請選擇“學術簡歷”匯出。" }
      else if code=="zh" { "学术经历栏目在学术简历附件中，请选择“学术简历”导出。" }
      else if code=="ja" { "The academic career fields are in the Curriculum vitae attachment. Select that attachment to export them." }
      else if german { "Die Angaben zum wissenschaftlichen Werdegang gehören in den Lebenslauf. Wählen Sie den Anhang „Curriculum vitae“ für den Export." }
      else { "The academic career fields are in the Curriculum vitae attachment. Select that attachment to export them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (mode!="publications") and ("peer-reviewed","non-peer-reviewed","monographs","patents","submitted","other-publications",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "出版物欄目在完整出版物清單中，請選擇對應附件匯出。" }
      else if code=="zh" { "出版物栏目在完整出版物清单中，请选择对应附件导出。" }
      else if code=="ja" { "The publication fields are in the Complete publication list. Select that attachment to export them." }
      else if german { "Die Publikationsangaben gehören in die vollständige Publikationsliste. Wählen Sie den Anhang „Complete publication list“ für den Export." }
      else { "The publication fields are in the Complete publication list. Select that attachment to export them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (mode!="key-publications") and ("key-entries",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "主要出版物在獨立附件中，請選擇“主要出版物”匯出。" }
      else if code=="zh" { "主要出版物在独立附件中，请选择“主要出版物”导出。" }
      else if code=="ja" { "The selected works are in the Selected key publications attachment. Select it to export them." }
      else if german { "Die ausgewählten Publikationen gehören in den Anhang „Selected key publications“. Wählen Sie diesen für den Export." }
      else { "The selected works are in the Selected key publications attachment. Select it to export them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
