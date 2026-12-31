#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  let aff-mark(n) = numbering("a", n)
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
  let title-parts = (("author-contributions", "Author contributions"), ("competing-interests", "Financial disclosures"), ("funding-support-and-role-of-the-sponsor", "Funding/Support and role of the sponsor"),)
  let abstract-parts = (
    (("abstract-background-objective","abstract-background","abstract-objective"),"Background and Objective"),
    (("abstract-methods","abstract-design-setting-and-participants","abstract-outcome-measurements-and-statistical-analysis"),"Methods"),
    (("abstract-key-findings-limitations","abstract-results-and-limitations"),"Key Findings and Limitations"),
    (("abstract-conclusions-clinical-implications","abstract-conclusions"),"Conclusions and Clinical Implications"),
  )
  let advancing = has("what-study-adds") or has("abstract-patient-summary")
  let has-abstract = has("abstract") or abstract-parts.any(x => x.first().any(has)) or advancing
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 2.5cm)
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
  set page(header: context {
    if counter(page).get().first() > 1 { align(right, counter(page).display("1")) }
  }, numbering: none)
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  let print-title() = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
          let present=a.at("present_address",default:"")
          if present not in ("",none){footnote([Present address: #present])}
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
    if named {
      field("correspondence_address", [Correspondence address:])
      field("correspondence_phone", [Telephone:])
      field("correspondence_fax", [Fax:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join("; ")]
      parbreak()
    }
  }
  let print-advancing() = if advancing {
    heading(numbering:none)[Advancing Practice]
    for (k,title) in (("what-study-adds","What does the study add?"),("abstract-patient-summary","Patient Summary")) {
      if has(k){[#strong(title) #slot(k)];parbreak()}
    }
  }
  let print-abstract() = {
    if has("abstract") or abstract-parts.any(x=>x.first().any(has)) {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (keys,title) in abstract-parts {
        if keys.any(has) { [#strong(title + ":") #for k in keys {if has(k){slot(k);parbreak()}}];parbreak() }
      }
    }
    print-advancing()
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-body() = {
    let body=slot("body")
    let pieces=if has("body") {body.fields().at("children",default:(body,))} else {()}
    let defs=(
      ("introduction","Introduction",([Introduction],[INTRODUCTION])),
      ("methods","Materials and Methods",([Methods],[METHODS],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ("results","Results",([Results],[RESULTS])),
      ("discussion","Discussion",([Discussion],[DISCUSSION])),
      ("conclusions","Conclusions",([Conclusion],[Conclusions],[CONCLUSIONS])),
    )
    let indices=defs.map(d=>pieces.position(el=>el.func()==heading and el.fields().at("depth",default:0)==1 and (el.body in d.at(2) or (d.first()=="results" and lower(number-text(el.body)) in ("results and discussion","results & discussion")))))
    if indices.all(v=>v==none){for d in defs.slice(0,2){part(d.first(),d.at(1))};body;for d in defs.slice(2){part(d.first(),d.at(1))};return}
    let placements=defs.enumerate().filter(((i,d))=>indices.at(i)==none).map(((i,d))=>(
      {let next=indices.slice(i+1).find(v=>v!=none);if next==none{pieces.len()}else{next}},d
    ))
    for (i,el) in pieces.enumerate() {
      for (_,d) in placements.filter(((j,d))=>j==i){part(d.first(),d.at(1))}
      el
      if i in indices {let k=defs.at(indices.position(v=>v==i)).first();if has(k){slot(k);parbreak()}}
    }
    for (_,d) in placements.filter(((j,d))=>j==pieces.len()){part(d.first(),d.at(1))}
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  let capture(content,only:false) = {
    show figure.where(kind:image).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<eu-art>])
      }
    }
    show table: t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<eu-art>])
    if only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote: f=>context{pdf.artifact([#metadata(f.location())<eu-hidden-note>])}
      content
    }else{content}
  }
  show footnote.entry: f=>context if not query(<eu-hidden-note>).any(m=>m.value==f.note.location()){f}
  let replay(kind,legends:false) = context {
    for (i,x) in query(<eu-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate() {
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if x.n!=none{[#x.supplement #x.n. #x.title]}else{x.title}
      if kind==table and cap!=none{block(width:100%,sticky:true,below:8pt,cap)}
      if not legends {set par.line(numbering:none);x.body}
      if kind==image and cap!=none {block(width:100%,above:8pt,cap)}
      x.translated
      if x.note!=none{block(width:100%,above:4pt,x.note)}
      if not legends{x.footnotes}
    }
  }
  if mode in ("figures-file","tables-file","legends-file") {
    set par.line(numbering:none)
    set footnote.entry(separator:none)
    capture({print-body();slot("tables");slot("figures")},only:true)
    if mode=="legends-file"{part("figure-legends","Figure legends")}
    replay(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      print-body()
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "advancing-practice" {
    print-advancing()
  } else if mode == "message-file" {
    part("take-home-message", "Take home message")
  } else if mode == "title-page" {
    print-title()
    print-keywords()
  } else {
    print-title()
    print-keywords()
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    print-abstract()
    if has-abstract and has-main { pagebreak(weak: true) }
    if is-main {capture({print-body();slot("tables");slot("figures")})}else{print-body()}
    part("ai-disclosure", "Declaration of Generative AI and AI-assisted technologies in the writing process")
    part("acknowledgements", "Acknowledgments", allow: named)
    print-references(fresh: true)
    if is-main {context {
      let art=query(<eu-art>).map(m=>m.value)
      if has("figure-legends") or art.any(x=>x.kind==image){
        pagebreak(weak:true)
        part("figure-legends","Figure legends")
        replay(image,legends:true)
      }
      if art.any(x=>x.kind==table){pagebreak(weak:true);replay(table)}
      if art.any(x=>x.kind==image){pagebreak(weak:true);replay(image)}
    }
    }else{
      part("tables","Tables",fresh:true)
      part("figure-legends","Figure legends",fresh:true)
      part("figures","Figures",fresh:true)
    }
    if not is-main { part("take-home-message", "Take home message") }
    if not is-main { print-supplement() } else if has("appendix") {
      [Appendix material is supplied separately.]
    }
  }
}
