#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let mode=meta.at("document_mode",default:"complete")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let lead=15.6pt

  let authors = if meta.is_blind { () } else { meta.authors }
  let author-name(a) = {
    let en = a.at("name_en", default: "")
    if en != "" and en != a.name { [#en (#a.name)] } else { a.name }
  }
  let unit-name(u) = {
    let en = u.at("name_en", default: "")
    if en != "" { en } else { u.name }
  }
  let units = authors.map(a => a.affiliation_list.map(unit-name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none,
    footer: context if counter(page).get().first() > 1 { align(right, counter(page).display("1")) })
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: n => text(size: 10pt, str(n))) if meta.at("line_numbers", default: false)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading: set block(above: 15.6pt, below: 15.6pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 15.6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure: set block(above: 24pt, below: 24pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  set table(align: left + top, fill: none, inset: (x: 4pt, y: 7.8pt), stroke: (_, y) => (
    top: if y == 0 { 0.75pt } else { none }, bottom: if y == 0 { 0.5pt } else { none }))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 24pt, below: 24pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 24pt, gap: 5pt)
  let art(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<aha-art>])
  }
  let body-content()={s("body");s("tables");s("figures")}
  let capture(source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is presented after the reference list.]}else if mode=="main"{[is supplied separately.]}else{[is presented after the tables.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<aha-art>
      #if not source-only{block(above:6pt,below:6pt)[[Unnumbered table] is presented after the reference list.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<aha-source-note>])}
      pdf.artifact(body-content())
    }else{body-content()}
  }
  let mark(n)=("*","†","‡","§","||","#","**").at(n - 1,default:str(n))
  show footnote.entry:e=>context if not query(<aha-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<aha-source-note>).any(m=>m.value==e.note.location()){e}
  let table-notes(body,i,note:none)={
    counter("aha-note").update(0)
    context{
      {show footnote:f=>{
        counter("aha-note").step()
        context{
          let n=counter("aha-note").get().first()
          [#super(mark(n))#metadata((table:i,loc:f.location(),mark:mark(n),body:f.body))<aha-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for m in query(<aha-table-note>).filter(x=>x.value.table==i){block(above:lead,[#super(m.value.mark) #m.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    set par(leading:lead,spacing:lead)
    for (i,p) in query(<aha-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:6pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        p.translated
        table-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        p.translated;p.note;p.footnotes
      }
    }
  }
  let supplement()={
    if has(s("appendix")) or has(s("supplement")){
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      heading(numbering:none)[Supplemental Material]
      s("appendix");s("supplement")
    }
  }
  let perspective()={
    let known=has(s("what-is-known")) or has(s("what-the-study-adds"))
    if known or has(s("clinical-perspective")){
      let parent=meta.at("perspective_format",default:"clinical")=="clinical" or not known
      if parent{heading(numbering:none)[Clinical Perspective]}
      s("clinical-perspective")
      if has(s("what-is-known")){heading(numbering:none,level:if parent{2}else{1})[What is Known];s("what-is-known")}
      if has(s("what-the-study-adds")){heading(numbering:none,level:if parent{2}else{1})[What the Study Adds];s("what-the-study-adds")}
    }
  }
  let graphic()={
    set figure(numbering:none)
    show figure:f=>context{
      let p=oni-parts(f)
      if p==none{f.body}else{p.body;if has(p.title){block(above:6pt,p.title)};p.note;p.translated;p.footnotes}
    }
    s("graphical-abstract")
  }
  if mode=="perspective"{perspective()}
  else if mode=="graphical"{set page(width:15cm,height:15cm,margin:0pt,footer:none);align(center+horizon,graphic())}
  else if mode=="figures"{capture(source-only:true);replay(image)}
  else if mode=="supplement"{supplement()}
  else{
  block(width: 100%, below: 15.6pt, text(weight: "bold", meta.title))
  if authors.len() > 0 {
    block(width: 100%, below: 15.6pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 [, ]
        author-name(a)
        let degree = a.at("degree", default: "")
        if degree==""{degree=meta.at("author_degrees",default:"").split(";").at(i,default:"")}
        if degree != "" { [, #degree] }
        let ns = a.affiliation_list.map(x => units.position(u => u == unit-name(x))).filter(x => x != none).map(n => str(n + 1)).dedup()
        if ns.len() > 0 { super(ns.join(",")) }
      }
    })
    for (i,u) in units.enumerate() {
      block(width:100%, above: 0pt, below: 15.6pt, [#super(str(i + 1)) #u])
    }
  }
  let short = meta.at("short_title", default: "")
  if short != "" { [*Short Title:* #short]; parbreak() }
  if authors.len() > 0 {
    let choice = meta.at("corresponding_index", default: none)
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let emails = authors.filter(a => a.at("email", default: none) not in (none, ""))
    let recipient = if choice != none and choice >= 1 and choice <= authors.len() {
      authors.at(int(choice) - 1)
    } else if marked.len()>0 {marked.first()} else if emails.len() == 1 { emails.first() } else { none }
    if recipient != none {
      [*Corresponding Author:* #author-name(recipient)]
      parbreak()
      let adr = meta.at("correspondence_address", default: "")
      if adr != "" { adr; parbreak() }
      let mail = recipient.at("email", default: none)
      if mail not in (none,"") { [E-mail: #mail]; parbreak() }
      let additional = (meta.at("co_corresponding_index_2", default:none), meta.at("co_corresponding_index_3", default:none)).filter(n => n != none and n >= 1 and n <= authors.len() and n != choice).dedup()
      for n in additional {
        let a = authors.at(int(n) - 1)
        if a != recipient {
          [*Co-corresponding Author:* #author-name(a)]
          parbreak()
          let mail = a.at("email", default:none)
          if mail not in (none,"") { [E-mail: #mail]; parbreak() }
        }
      }
    }
  }
  else if not meta.is_blind {
    let adr = meta.at("correspondence_address", default: "")
    if adr not in (none, "") { [*Corresponding Author:* #adr]; parbreak() }
  }
  let wc = meta.at("word_count", default: none)
  if wc != none and wc > 0 { [*Total Word Count:* #str(int(wc))]; parbreak() }
  let abs-parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  if has(s("abstract")) or abs-parts.any(x=>has(s(x.first()))){
    pagebreak(weak:true)
    heading(numbering:none)[Abstract]
    s("abstract")
    for (k,l) in abs-parts{if has(s(k)){block(above:lead,[*#l:* #s(k)])}}
    if has(s("trial-registration")){block(above:lead,[*Clinical Trial Registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(above:lead,[*Key Words:* #meta.keywords_list.join("; ")])}
    pagebreak(weak:true)
  }
  if has(s("clinical-perspective")) or has(s("what-is-known")) or has(s("what-the-study-adds")){
    perspective()
    pagebreak(weak:true)
  }
  if has(s("graphical-abstract")){
    if mode=="complete"{heading(numbering:none)[Graphic Abstract];graphic();pagebreak(weak:true)}
    else{[Graphic abstract is supplied separately.];parbreak()}
  }
  if has(s("abbreviations")) { heading[Non-standard Abbreviations and Acronyms]; s("abbreviations") }
  capture()
  if has(s("acknowledgements")) and not meta.is_blind { heading[Acknowledgments]; s("acknowledgements") }
  if has(s("funding")) and not meta.is_blind { heading[Sources of Funding]; s("funding") }
  let disclosure=s(if meta.is_blind{"disclosures-blind"}else{"disclosures"})
  if has(disclosure){heading[Disclosures];disclosure}
  else if meta.at("conflict_status",default:"unspecified")=="none"{heading[Disclosures];[None]}
  if has(s("supplemental-material")) { heading[Supplemental Material]; s("supplemental-material") }
  if has(s("group-members")) and not meta.is_blind{heading(numbering:none)[Appendix];s("group-members")}
  if has(s("novelty-significance")){heading[Novelty and Significance];s("novelty-significance")}
  if has(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    pagebreak(weak:true)
    heading[References]
    render-bib(s("bibliography"),size:12pt,hanging-indent:1.5em,leading:lead,entry-spacing:lead)
  }
  if mode=="main"{
    context if query(<aha-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure Legends];replay(image,legends:true);s("figure-legends")
    }
  }
  context if query(<aha-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
  if mode=="complete"{
    context if query(<aha-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image)}
    if has(s("figure-legends")){heading(numbering:none)[Additional figure legends];s("figure-legends")}
    if has(s("appendix")) or has(s("supplement")){pagebreak(weak:true);supplement()}
  }else if has(s("appendix")) or has(s("supplement")){[Supplemental material is supplied separately.]}
  }
}
