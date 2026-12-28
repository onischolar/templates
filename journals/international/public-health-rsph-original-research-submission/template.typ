#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_mode", default: "manuscript")
  let complete = mode == "complete"
  let named = not meta.is_blind and (((mode == "complete" or mode in ("title-page","cover"))) or mode in ("manuscript",))
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4", margin:1in, numbering:"1", number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif, size:12pt, lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false, first-line-indent:0pt, leading:15.6pt, spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,width:100%,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show selector(heading.where(level:3)).or(heading.where(level:4)):set text(style:"italic",weight:"regular")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:e=>context {
    if not query(<artwork-hidden-note>).any(m=>m.value==e.note.location()) { e }
  }
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt) }
      else { s("bib_manual") }
    }
  }
  let titlepage() = {
    if has(meta.title) {
      block(width:100%,below:15.6pt,sticky:true,text(weight:"bold",meta.title))
    }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      let display=meta.at("author_display_names",default:"").split(";")
      for (i,a) in authors.enumerate() {
        [#if has(display.at(i,default:"")){display.at(i)}else{a.name}#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}]
        parbreak()
        for u in units(a) { u; parbreak() }
        if a.at("corresponding",default:false) { pair([Correspondence],a.at("email",default:"")) }
        else { pair([Email],a.at("email",default:"")) }
      }
      pair([Correspondence address], meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
      field([Declaration of interests],s("conflict-of-interest"))
    }
  }
  let abkeys = ("abstract","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion",)
  let ab-present = abkeys.any(k=>has(s(k))) or meta.keywords_list.len()>0
  let abstractpart() = {
    if abkeys.any(k=>has(s(k))) {
      heading[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      pair([Objectives],s("abstract-objective"))
      pair([Study design],s("abstract-design"))
      pair([Methods],s("abstract-methods"))
      pair([Results],s("abstract-results"))
      let endings=("abstract-conclusion","abstract-conclusions").filter(k=>has(s(k))).map(s)
      if endings.len()>0 { pair([Conclusions],endings.join([ ])) }
    }
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; ")) }
  }
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
  }
  let art-anchor(kind,n)=label("submission-art-"+(if kind==table {"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let tag=if r.supplement==auto {f.supplement}else{r.supplement}
      let caption=[#if tag!=none {[#tag ]}#numbering(f.numbering,n)]
      link(art-anchor(f.kind,n),caption)
    } else { r }
  }
  let art(kind) = context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if mode!="artwork" or i>0 or (kind==image and query(<submission-art>).any(m=>m.value.kind==table)) { pagebreak(weak:true) }
      pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])
      let cap=block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])
      if kind==table { cap; item.body }
      else {
        if complete or mode=="artwork" { align(center,item.body) }
        cap
      }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let printbody() = {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):record-art
    show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>])
    if has(s("body")) { s("body"); parbreak() }
  }
  let appendices() = {
    if has(s("appendix")) {
      context {
        let old=counter(heading).get()
        counter(heading).update(0)
        let fc=counter(figure.where(kind:image)).get()
        let tc=counter(figure.where(kind:table)).get()
        let ec=counter(math.equation).get()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1 { [Appendix #numbering("A",..ns.pos())] }else{numbering("A.1",..ns.pos())}, supplement:[Appendix])
        let appendix-number(n)=[#numbering("A",calc.max(1,counter(heading).get().first())).#n]
        show figure.where(kind:image):set figure(numbering:appendix-number)
        show figure.where(kind:table):set figure(numbering:appendix-number)
        set math.equation(numbering:n=>[(#appendix-number(n))])
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let content=s("appendix")
        if not content.at("children",default:(content,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
        content
        counter(heading).update(old)
        counter(figure.where(kind:image)).update(fc)
        counter(figure.where(kind:table)).update(tc)
        counter(math.equation).update(ec)
      }
    }
  }
  let supp() = {
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references],s("supplementary-references"))
  }
  let artwork() = {
    place(top+left,{
      show selector(text).or(heading,math.equation,raw): _=>[]
      show footnote:f=>context [#metadata(f.location())<artwork-hidden-note>]
      show selector(figure.where(kind:table)).or(figure.where(kind:image)):record-art
      show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>])
      if has(s("body")) { s("body") }
    })
    art(table)
    context for t in query(<submission-plain-table>) { pagebreak(weak:true); t.value }
    if has(s("tables")) { pagebreak(weak:true); s("tables") }
    art(image)
    if has(s("figures")) { pagebreak(weak:true); s("figures") }
    field([Figure legends],s("figure-legends"))
  }
  let tablepart() = {
    art(table)
    context for t in query(<submission-plain-table>) { pagebreak(weak:true); t.value }
    if has(s("tables")) { pagebreak(weak:true); s("tables"); parbreak() }
  }
  let figurepart() = {
    {
      show figure.where(kind:image):record-art
      if has(s("figures")) { s("figures"); parbreak() }
    }
    art(image)
    if has(s("figure-legends")) { pagebreak(weak:true); field([Figure legends],s("figure-legends")) }
    if not complete { context {
      if query(<submission-art>).any(m=>m.value.kind==image) {
        block(above:8pt)[Submit the original figure files separately. Choose Export mode → Separate artwork for the figure content.]
      }
    } }
  }
  if mode=="title-page" { titlepage() }
  else if mode=="cover" { titlepage(); field([Cover letter],s("cover-letter")) }
  else if mode=="artwork" { artwork() }
  else if mode=="graphical" { field([Graphical abstract],s("graphical-abstract")) }
  else if mode=="supplement" {
    heading[Supplementary material]
    supp()
    refs()
  }
  else {
    titlepage()
    if ab-present or ("body","bibliography").any(k=>has(s(k))) { pagebreak(weak:true) }
    abstractpart()
    if ab-present and has(s("body")) { pagebreak(weak:true) }
    printbody()
    let disclosures=if named {("acknowledgements","ethics","consent","funding","author-contributions","blinded-ethics","blinded-consent","blinded-funding","blinded-competing-interests")}else{("blinded-ethics","blinded-consent","blinded-funding","blinded-competing-interests")}
    if disclosures.any(k=>has(s(k))) {
      heading[Acknowledgements]
      if named {
        if has(s("acknowledgements")) { s("acknowledgements");parbreak() }
        pair([Ethical approval],if has(s("ethics")){s("ethics")}else{s("blinded-ethics")})
        pair([Informed consent],if has(s("consent")){s("consent")}else{s("blinded-consent")})
        pair([Funding],if has(s("funding")){s("funding")}else{s("blinded-funding")})
        pair([Author contributions],s("author-contributions"))
        if complete and has(s("ethics")){pair([Ethical approval (blinded)],s("blinded-ethics"))}
        if complete and has(s("consent")){pair([Informed consent (blinded)],s("blinded-consent"))}
        if complete and has(s("funding")){pair([Funding (blinded)],s("blinded-funding"))}
        if complete or not has(s("conflict-of-interest")){pair([Competing interests (blinded)],s("blinded-competing-interests"))}
      } else {
        pair([Ethical approval],s("blinded-ethics"))
        pair([Informed consent],s("blinded-consent"))
        pair([Funding],s("blinded-funding"))
        pair([Competing interests],s("blinded-competing-interests"))
      }
    }
    field([AI disclosure],s("ai-disclosure"))
    field([Data availability],s("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")) { pagebreak(weak:true); refs() }
    tablepart()
    figurepart()
    if has(s("appendix")) { pagebreak(weak:true); appendices() }
    if ("supplementary","supplementary-references").any(k=>has(s(k))) {
      if complete { heading[Supplementary material]; supp() }
      else { block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.] }
    }
    if has(s("graphical-abstract")) {
      if complete { field([Graphical abstract],s("graphical-abstract")) }
      else { block(above:8pt)[Submit the graphical abstract separately. Choose Export mode → Graphical abstract.] }
    }
    if named and has(s("cover-letter")) {
      block(above:8pt)[Choose Export mode → Cover letter for the separate submission letter.]
    }
  }
}
