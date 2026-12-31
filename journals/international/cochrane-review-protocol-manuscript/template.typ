#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("disclosure-of-artificial-intelligence-use": slots.at("disclosure-of-artificial-intelligence-use-blind", default: none))} else {slots}
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let aff-mark(n) = str(n)
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let group(k, title, children, level: 1) = {
    if has(k) or children.any(x=>has(x.first())) {
      heading(level: level, numbering: none, title)
      if has(k) { slot(k); parbreak() }
      for (key,name) in children { part(key,name,level:level+1,allow:not (key in ("acknowledgements","author-contributions","competing-interests") and not named)) }
    }
  }
  let title-parts = ()
  let abstract-parts = (("abstract-rationale", "Rationale"), ("abstract-objectives", "Objectives"), ("abstract-search-methods", "Search methods"), ("abstract-eligibility-criteria", "Eligibility criteria"), ("abstract-outcomes", "Outcomes"), ("abstract-risk-of-bias", "Risk of bias"), ("abstract-synthesis-methods", "Synthesis methods"), ("abstract-included-studies", "Included studies"), ("abstract-synthesis-of-results", "Synthesis of results"), ("abstract-authors-conclusions", "Authors’ conclusions"), ("abstract-funding", "Funding"), ("abstract-registration", "Registration"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      part("introduction", "Introduction")
      part("methods", "Methods")
      part("results", "Results")
      if has("body") { slot("body"); parbreak() }
      part("discussion", "Discussion")
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    print-abstract()
    print-keywords()
    part("plain-language-summary", "Plain language summary")
    part("summary-of-findings", "Summary of findings")
    group("background", "Background", (("description-of-condition", "Description of the condition"), ("description-of-intervention", "Description of the intervention and how it might work"), ("why-important", "Why it is important to do this review"),))
    part("objectives", "Objectives")
    part("introduction", "Introduction")
    if ("methods","differences-between-protocol-and-review","criteria-for-considering-studies","types-of-studies","types-of-participants","types-of-interventions","outcome-measures","critical-outcomes","important-outcomes","search-methods-for-identification-of-studies","electronic-searches","searching-other-resources","data-collection-and-analysis","selection-of-studies","data-extraction-and-management","risk-of-bias-assessment-in-included-studies","measures-of-treatment-effect","unit-of-analysis-issues","dealing-with-missing-data","reporting-bias-assessment","synthesis-methods","investigation-of-heterogeneity-and-subgroup-analysis","sensitivity-analysis","certainty-of-the-evidence-assessment","equity-considerations","consumer-involvement").any(has) {
      heading(numbering:none)[Methods]
      if has("methods") { slot("methods"); parbreak() }
      part("differences-between-protocol-and-review","Differences between protocol and review",level:2)
      group("criteria-for-considering-studies","Criteria for considering studies for this review",(("types-of-studies", "Types of studies"), ("types-of-participants", "Types of participants"), ("types-of-interventions", "Types of interventions"),),level:2)
      group("outcome-measures","Outcome measures",(("critical-outcomes", "Critical outcomes"), ("important-outcomes", "Important outcomes"),),level:2)
      group("search-methods-for-identification-of-studies","Search methods for identification of studies",(("electronic-searches", "Electronic searches"), ("searching-other-resources", "Searching other resources"),),level:2)
      group("data-collection-and-analysis","Data collection and analysis",(("selection-of-studies", "Selection of studies"), ("data-extraction-and-management", "Data extraction and management"), ("risk-of-bias-assessment-in-included-studies", "Risk of bias assessment in included studies"), ("measures-of-treatment-effect", "Measures of treatment effect"), ("unit-of-analysis-issues", "Unit of analysis issues"), ("dealing-with-missing-data", "Dealing with missing data"), ("reporting-bias-assessment", "Reporting bias assessment"), ("synthesis-methods", "Synthesis methods"), ("investigation-of-heterogeneity-and-subgroup-analysis", "Investigation of heterogeneity and subgroup analysis"), ("sensitivity-analysis", "Sensitivity analysis"), ("certainty-of-the-evidence-assessment", "Certainty of the evidence assessment"),),level:2)
      part("equity-considerations","Equity considerations",level:2)
      part("consumer-involvement","Consumer involvement",level:2)
    }
    if ("results","results-of-search","included-studies","excluded-studies","risk-of-bias-in-included-studies","synthesis-of-results","equity-assessment","reporting-biases").any(has) {
      heading(numbering:none)[Results]
      if has("results") { slot("results"); parbreak() }
      group("description-of-studies","Description of studies",(("results-of-search", "Results of the search"), ("included-studies", "Included studies"), ("excluded-studies", "Excluded studies"),),level:2)
      for (key,name) in (("risk-of-bias-in-included-studies", "Risk of bias in included studies"), ("synthesis-of-results", "Synthesis of results"), ("equity-assessment", "Equity assessment"), ("reporting-biases", "Reporting biases"),) { part(key,name,level:2) }
    }
    if has("body") { slot("body"); parbreak() }
    group("discussion","Discussion",(("summary-main-results", "Summary of main results"), ("limitations-evidence", "Limitations of the evidence included in the review"), ("limitations-review-processes", "Limitations of the review processes"), ("agreements-disagreements", "Agreements and disagreements with other studies or reviews"),))
    group("authors-conclusions","Authors’ conclusions",(("implications-for-practice", "Implications for practice"), ("implications-for-research", "Implications for research"),))
    if not is-main { print-supplement() } else {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately.", "附录需另交。", "附錄須另行提交。")))
      }
    }
    group("declarations-and-contributions","Declarations and contributions",(("acknowledgements", "Acknowledgements"), ("author-contributions", "Contributions of authors"), ("competing-interests", "Declarations of interest"), ("sources-of-support", "Sources of support"), ("registration-and-protocol", "Registration and protocol"), ("data-code-and-other-materials", "Data, code and other materials"), ("disclosure-of-artificial-intelligence-use", "Disclosure of artificial intelligence use"), ("published-notes", "Published notes"), ("what-s-new", "What’s new"), ("history", "History"),))
    if (("references-to-included-studies", "References to studies included in this review"), ("references-to-excluded-studies", "References to studies excluded from this review"), ("references-to-studies-awaiting-assessment", "References to studies awaiting assessment"), ("references-to-ongoing-studies", "References to ongoing studies"), ("additional-references", "Additional references"), ("other-published-versions", "References to other published versions of this review"),).any(x=>has(x.first())) {
      heading(numbering:none)[References]
      for (key,name) in (("references-to-included-studies", "References to studies included in this review"), ("references-to-excluded-studies", "References to studies excluded from this review"), ("references-to-studies-awaiting-assessment", "References to studies awaiting assessment"), ("references-to-ongoing-studies", "References to ongoing studies"), ("additional-references", "Additional references"), ("other-published-versions", "References to other published versions of this review"),) { part(key,name,level:2) }
    }
    print-references(fresh: false)
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures", if is-main and false { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: false)
  }
}
