#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "manuscript")
  let is-main = mode == "manuscript"
  let revision = get("submission_stage", default: "initial") == "revision"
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
  let title-parts = (("funding", "Funding"), ("competing-interests", "Conflict of interest"), ("patient-consent", "Patient consent"), ("irb-approval", "IRB approval"), ("trial-registration", "Trial registration"), ("ai-disclosure", "AI disclosure"), ("article-type-checklist", "Article-type checklist"), ("previous-dissemination", "Previous dissemination"),)
  let abstract-parts = (("abstract-background", "Background"), ("abstract-objective", "Objective"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-limitations", "Limitations"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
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
  show figure.where(kind: table): set figure(numbering: "I")
  show figure.where(kind: table): set figure.caption(position: bottom)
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
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
          if a.at("equal_contribution",default:false){super("†")}
          if a.at("note",default:"")!=""{footnote(a.note)}
          if a.at("present_address",default:"")!=""{footnote([Present address: #a.present_address])}
        }
      })
      if author-list.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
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
      field("correspondence_phone", [Telephone:])
      field("correspondence_fax", [Fax:])
      field("social_handle", [Social media:])
    }
    if details {
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      field("capsule_word_count", [Capsule summary word count:])
      field("figure_count", [Figures:])
      field("table_count", [Tables:])
      field("reference_count", [References:])
      let fund=if named{"funding"}else{"funding-blind"}
      let coi=if named{"competing-interests"}else{"competing-interests-blind"}
      let consent=if named{"patient-consent"}else{"patient-consent-blind"}
      if has(fund){part(fund,"Funding")}else if get("funding_status")=="none"{[Funding: none.];parbreak()}
      part(coi,"Conflict of interest")
      if has(consent){part(consent,"Patient consent")}else if get("consent_status")=="not-applicable"{[Patient consent: Not applicable.];parbreak()}
      for (k,title) in title-parts.slice(3) { if k=="ai-disclosure" and not named{part("ai-declaration-blind",title)}else if named or k=="article-type-checklist"{part(k,title)} }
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
        if has(k) { if get("abstract_format",default:"structured")=="standard"{slot(k)}else{[#strong(title + ":") #slot(k)]}; parbreak() }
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=range(26).map(i=>numbering("a",i+1))
  let sym(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let body-content()={
    part("introduction","Introduction")
    part("methods","Methods")
    part("results","Results")
    if has("body"){slot("body");parbreak()}
    part("discussion","Discussion")
    part("tables","Tables")
    part("figures","Figures")
    if has("appendix"){part("appendix","Additional material")}
  }
  let source-images(content, main:false)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<image-art>])
      }else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:f.body,title:if f.caption!=none{f.caption.body}else{none},note:none,translated:none,footnotes:[]))<image-art>])
      }
    }
    if main{content}else{
      show figure.where(kind:table):it=>pdf.artifact([])
      show table:it=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  let image-art()=context{
    for x in query(<image-art>).map(m=>m.value){
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
      align(center,x.body)
    }
  }
  let protocol()={
    heading(numbering:none)[For editor/reviewer reference only]
    part("study-protocol","Study protocol")
    part("statistical-analysis-plan","Statistical analysis plan")
  }
  if mode=="protocol"{
    protocol()
  }else if mode=="figures-file"{
    set footnote.entry(separator:none)
    source-images(body-content())
    image-art()
    part("figure-legends","Figure legends")
  }else{
    print-title()
    if (meta.title!="" or author-list.len()>0) and (has-abstract or has-main){pagebreak(weak:true)}
    print-abstract()
    print-keywords()
    part("capsule-summary","Capsule summary")
    if has-abstract and has-main{pagebreak(weak:true)}
    if revision{source-images(body-content(),main:true)}else{body-content()}
    part("acknowledgements","Acknowledgments",allow:named)
    part("author-contributions","Author contributions",allow:named)
    part("abbreviations","Abbreviations",fresh:true)
    print-references(fresh:true)
    part("figure-legends","Figure legends",fresh:revision)
    if revision{context if query(<image-art>).len()>0{pagebreak(weak:true);image-art()}}
    if has("study-protocol") or has("statistical-analysis-plan"){
      if is-main{block([The study protocol and statistical analysis plan are supplied separately for editorial and peer review.])}
      else{pagebreak(weak:true);protocol()}
    }
  }
}
