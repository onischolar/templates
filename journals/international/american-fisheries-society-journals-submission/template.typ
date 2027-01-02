#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let mcf=lower(meta.at("journal_name",default:""))=="marine and coastal fisheries"
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let table-body(body)=context{
    let start=here()
    counter("mcf-table-note").update(0)
    {
      show footnote:f=>{
        counter("mcf-table-note").step()
        context{
          let mark=numbering("a",counter("mcf-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mcf-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<mcf-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let alt-layout(p)=if mcf and p.kind==table{
    p.words
    if p.above{p.captions;v(6pt,weak:true)}
    table-body(p.body)
    if not p.above{v(6pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,p.note)}
  }else if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if meta.at("document_mode",default:"review-copy")=="anonymous-main" and p.kind==image {
      p.captions
      alt-line(meaningful-alt(p.body,p.title))
      if p.note!=none {block(p.note)}
      p.footnotes
    } else {alt-layout(p)}
  })
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode in ("review-copy", "title-page", "anonymous-main",)
  let authors = if named {meta.authors} else {()}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = if has(k) {
    let content = slot(k)
    let children = content.fields().at("children", default: (content,))
    if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
      heading(numbering: none, title)
    }
    content
    parbreak()
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  show footnote.entry:f=>context{
    if not query(<visible-hidden-note>).any(m=>m.value==f.note.location()) and (not mcf or (not query(<mcf-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<mcf-endnote>).any(m=>m.value.origin==f.note.location()))){f}
  }
  let endnote(f)=context{
    counter("mcf-endnote").step()
    context{
      let n=counter("mcf-endnote").get().first()
      [#metadata((n:n,body:f.body,origin:f.location()))<mcf-endnote>#link(label("mcf-note-"+str(n)),super(str(n)))]
    }
  }
  show footnote:f=>if mcf and mode in ("review-copy","anonymous-main"){endnote(f)}else{f}
  let endnotes()=context{
    let notes=query(<mcf-endnote>).map(m=>m.value)
    if notes.len()>0{
      heading(numbering:none)[Footnotes]
      for n in notes{block(width:100%,[#metadata(none)#label("mcf-note-"+str(n.n))#super(str(n.n)) #n.body])}
    }
  }
  let art-slots=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","native-language-abstract","introduction","methods","results","body","discussion","conclusion","tables","figures")+(if mcf{("appendix",)}else{()})
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      if p!=none {pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,captions:p.captions,note:p.note,translated:p.translated,footnotes:p.footnotes))<visible-art>])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,captions:[],note:none,translated:none,footnotes:[]))<visible-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<visible-hidden-note>])}
    pdf.artifact(content)
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)}
    else{slot("bib_manual")}
  }
  if mode in ("graphical-abstract","featured-image","cover-letter"){
    if mode!="cover-letter" or not meta.is_blind{slot(mode)}
  }else if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    if not mcf{part("appendix", "Appendix")}
    if has("supporting-information") or (not mcf and has("appendix")){refs()}
  } else if mode in ("figures-file","tables-file","legends-file"){
    set footnote.entry(separator:none)
    source-art(art-slots.map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context{
      let kind=if mode=="tables-file"{table}else{image}
      for (i,x) in query(<visible-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
        if mode!="legends-file" and i>0{pagebreak(weak:true)}
        if mode=="figures-file"{align(center,x.body)}
        else if mode=="tables-file"{
          if x.captions!=[]{block(width:100%,sticky:true,x.captions)}
          if mcf{table-body(x.body)}else{x.body}
          if x.note!=none{block(x.note)}
          if not mcf{x.footnotes}
        }else{
          x.captions
          alt-line(meaningful-alt(x.body,x.title))
          if x.note!=none{block(x.note)}
        }
      }
    }
    if mode=="legends-file"{part("figure-legends","Figure legends")}
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 12pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => filled(a.at("email", default: "")))
        contacts = if eligible.len() > 0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("journal_name", "Journal:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author contributions")}
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if mcf or has("abstract") or has("abstract-objective") or has("abstract-methods") or has("abstract-results") or has("abstract-conclusion") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        if mcf or has("abstract-objective") {[#strong("Objective:") #slot("abstract-objective")];parbreak()}
        if mcf or has("abstract-methods") {[#strong("Methods:") #slot("abstract-methods")];parbreak()}
        if mcf or has("abstract-results") {[#strong("Results:") #slot("abstract-results")];parbreak()}
        if mcf or has("abstract-conclusion") {[#strong("Conclusion:") #slot("abstract-conclusion")];parbreak()}
      }
      if mcf{part("native-language-abstract", "Native-language abstract")}
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      if not mcf{part("native-language-abstract", "Native-language abstract")}
      part("lay-summary", "Lay summary")
      part("introduction", "Introduction")
      part("methods", if mcf{"Methods"}else{"Materials and Methods"})
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author contributions")}
      if named {part("competing-interests", "Conflict of interest")}
      part("ethics", if mcf{"Ethics Statement"}else{"Ethical statement"})
      part("data-availability", "Data availability")
      refs()
      if mcf{endnotes()}
      part("tables", "Tables")
      part("figures", "Figures")
      part("figure-legends", "Figure legends")
      part("appendix", "Appendix")
      if not mcf or mode=="review-copy"{part("supporting-information", "Supporting information")}
      else if has("supporting-information"){[Supporting information is supplied separately.];parbreak()}
      if mcf{
        for (k,title) in (("graphical-abstract","Graphical abstract"),("featured-image","Featured image")){
          if mode=="review-copy"{part(k,title)}
          else if has(k){[#title is supplied separately.];parbreak()}
        }
        if named and has("cover-letter"){
          if mode=="review-copy"{part("cover-letter","Cover letter")}
          else{[The cover letter is supplied separately.];parbreak()}
        }
      }
    }
  }
}
