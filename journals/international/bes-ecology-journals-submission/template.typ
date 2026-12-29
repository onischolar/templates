#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"review-copy")
  let journal = get("journal",default:"standard")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind and mode in ("review-copy", "title-page", "manuscript")
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title,required:false) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    } else if required {heading(numbering:none,title)}
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:if meta.title=="" {"Untitled manuscript"} else {meta.title}, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align: bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18.6pt,below:18.6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:14pt,gap:5pt)
  let art-kind = if mode == "tables-file" { table } else { image }
  set footnote.entry(separator: none) if mode in ("figures-file", "tables-file")
  show footnote.entry: e => context if mode not in ("figures-file", "tables-file") or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let art-proof() = {
    {
      show figure.where(kind: image).or(figure.where(kind: table)): f => context {
        let p = oni-parts(f)
        if f.kind == art-kind {
          pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-art>])
        }
      }
      show image: it => if art-kind == image { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show table: it => if art-kind == table { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact(for k in ("acknowledgements", "author-contributions", "inclusion-statement", "data-availability", "data-sources", "data-sources-list", "competing-interests", "funding", "abstract", "abstract-point-1", "abstract-point-2", "abstract-point-3", "abstract-point-4", "abstract-translated", "abstract-zh", "data-code-review", "introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures", "figure-legends") { if has(k) and (not meta.is_blind or k not in ("acknowledgements", "author-contributions", "competing-interests", "data-availability", "data-sources", "funding", "inclusion-statement", "prior-presentations")) { slot(k) } })
    }
    context {
      let items = query(<proof-art>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none, if art-kind == image { [Figures] } else { [Tables] }) }
      for item in items {
        let cap = if item.n != none or item.title != none { block(width: 100%, sticky: art-kind == table, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        if art-kind == table { cap }
        if art-kind == image { align(center,item.body) } else { item.body }
        if art-kind == image { cap }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and (art-kind == table or not has("figure-legends")) { [No #if art-kind == table { [tables] } else { [figures] } are present in the main manuscript.] }
    }
    if art-kind == image { {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")} }
    if has("appendix") { [Appendix material remains in the complete checking copy or supplementary material export, as applicable.] }
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("supporting-information","Supporting information")
    part("appendix","Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    art-proof()
  } else if mode == "tables-file" {
    art-proof()
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
        }
      })
      for (i,u) in all-units.enumerate() {
        [#super(str(i+1)) #u];parbreak()
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {
        let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none))
        contacts=if eligible.len()>0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none) {[, #link("mailto:"+email,email)]}
        parbreak()
      }
      field("short_title","Running title:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("author-contributions", "Author contributions",required:authors.len()>1);part("inclusion-statement", "Statement on inclusion",required:true)}
  if named {part("data-availability", "Data availability statement",required:true)}
  if named {part("data-sources", "Data sources")}
  if named {
    if has("competing-interests"){part("competing-interests","Conflicts of interest")}
    else {heading(numbering:none)[Conflicts of interest];if get("no_competing_interests",default:false){[The authors declare no conflicts of interest.]}}
  }
  if named {part("funding", "Funding")}
  if journal=="methods" and not is-main {
    part("abstract-translated", "Translated abstract")
    part("abstract-zh", "中文摘要")
  }
  if not is-title {

  if has("abstract") or has("abstract-point-1") or has("abstract-point-2") or has("abstract-point-3") or has("abstract-point-4") {
    heading(numbering:none)[Abstract]
    if has("abstract") {slot("abstract");parbreak()}
    if journal=="ecology" {
      let points=range(1,5).filter(n=>has("abstract-point-"+str(n)))
      for (i,n) in points.enumerate() {
        [#strong(str(i+1)+".") #if i==points.len()-1{strong([Synthesis. ])}#slot("abstract-point-"+str(n))]
        parbreak()
      }
    }else{
    if has("abstract-point-1") {[#strong("1.") #slot("abstract-point-1")];parbreak()}
    if has("abstract-point-2") {[#strong("2.") #slot("abstract-point-2")];parbreak()}
    if has("abstract-point-3") {[#strong("3.") #slot("abstract-point-3")];parbreak()}
    if has("abstract-point-4") {[#strong("4.") #slot("abstract-point-4")];parbreak()}
    }
  }
  if journal!="methods" {
    part("abstract-translated", "Translated abstract")
    part("abstract-zh", "中文摘要")
  } else if is-main and (has("abstract-translated") or has("abstract-zh")) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic")[Translated abstract: Submit with the separate title page.])
  }
  if journal=="methods"{part("data-code-review", "Data/Code for peer review",required:true)}
  if meta.keywords_list.len()>0 {
    let keywords=if journal=="animal"{meta.keywords_list.sorted(key:x=>lower(x))}else{meta.keywords_list}
    [#strong("Keywords:") #keywords.join(", ")];parbreak()
  }
  if journal!="methods"{part("data-code-review", "Data/Code for peer review",required:journal=="ecology")}
  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  part("data-sources-list", "Data sources")
  part("tables", "Tables")
  part("figures", "Figures")
  part("figure-legends", "Figure legends")
  if has("appendix") and not is-main {part("appendix","Appendix")} else if mode == "manuscript" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix is supplied as separate supporting material.", "附录作为独立补充材料提交。", "附錄另作獨立補充材料提交。")))
    }
  }
  if not is-main {part("supporting-information","Supporting information")} else if mode == "manuscript" {
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information is supplied separately.", "支持材料另行提交。", "支援材料另行提交。")))
    }
  }
  }
  }
}
