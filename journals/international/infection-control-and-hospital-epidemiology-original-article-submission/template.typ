#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(if meta.is_blind and k in ("ai-disclosure","ethics","consent","data-availability") {k + "-blind"} else {k}, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode not in ("artwork","supplement","graphical","featured","response")
  let authors = if named { meta.authors } else { () }
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif, size:12pt, lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  set table(align:left+top,inset:(x:0.7em,y:7.8pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:set text(size:12pt)
  show footnote.entry:e=>context {
    if not query(<inline-body-note>).any(m=>m.value==e.note.location()) and not query(<artwork-hidden-note>).any(m=>m.value==e.note.location()) { e }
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
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt) }
    else { s("bib_manual") }
  }
  let titlepage() = {
    if has(meta.title) {
      block(width:100%,below:15.6pt,sticky:true,text(weight:"bold",meta.title))
    }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        [#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}]
        parbreak()
        for u in a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup() { u; parbreak() }
        if a.at("corresponding",default:false) { pair([Correspondence],a.at("email",default:"")) }
        else { pair([Email],a.at("email",default:"")) }
      }
      pair([Running title], meta.at("running_title",default:""))
      pair([Main text word count], meta.at("word_count",default:""))
      if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; ")) }
      pair([Correspondence address], meta.at("correspondence_address",default:""))
      pair([Business telephone], meta.at("correspondence_phone",default:""))
      pair([Fax], meta.at("correspondence_fax",default:""))
      pair([Reprint address], meta.at("reprint_address",default:""))
      pair([Previous presentation], meta.at("previous_presentation",default:""))
    }
  }
  let abkeys = ("abstract","abstract-objective","abstract-design","abstract-setting","abstract-participants","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion",)
  let trial = meta.at("trial_registration",default:"")
  let ab-present = abkeys.any(k=>has(s(k))) or has(trial) or meta.keywords_list.len()>0
  let abstractpart() = {
    if abkeys.any(k=>has(s(k))) or has(trial) {
      heading[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      pair([Objective],s("abstract-objective"))
      pair([Design],s("abstract-design"))
      pair([Setting],s("abstract-setting"))
      pair([Patients or participants],s("abstract-participants"))
      pair([Methods],s("abstract-methods"))
      pair([Results],s("abstract-results"))
      let endings=("abstract-conclusion","abstract-conclusions").filter(k=>has(s(k))).map(s)
      if endings.len()>0 { pair([Conclusions],endings.join([ ])) }
      pair([Clinical trials identifier],trial)
    }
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
        if mode=="complete" or mode=="artwork" { align(center,item.body) }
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
    show footnote:f=>context {
      [#metadata(f.location())<inline-body-note>]
      [ (#f.body)]
    }
    let method-extra() = {
      pair([Ethical approval],s("ethics"))
      pair([Informed consent],s("consent"))
    }
    let contents=s("body")
    let is-method(h)=h.func()==heading and h.at("body",default:none) in ([Methods],[METHODS],[Materials and methods],[Materials and Methods],[Methodology],[Method])
    let items=if has(contents) { contents.at("children",default:(contents,)) }else{()}
    {
      show heading:h=>{
        h
        if is-method(h) { method-extra() }
      }
      if has(contents) { contents; parbreak() }
    }
    if not items.any(is-method) { method-extra() }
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
    if mode!="complete" { context {
      if query(<submission-art>).any(m=>m.value.kind==image) {
        block(above:8pt)[Submit the original figure files separately.]
      }
    } }
  }
  if mode=="title-page" { titlepage() }
  else if mode=="cover" { titlepage(); field([Cover letter],s("cover-letter")) }
  else if mode=="artwork" { artwork() }
  else if mode=="supplement" {
    heading[Supplementary material]
    supp()
    refs()
  }
  else if mode=="graphical" { field([Graphical abstract],s("graphical-abstract")) }
  else {
    titlepage()
    if ab-present or ("body","bibliography").any(k=>has(s(k))) { pagebreak(weak:true) }
    abstractpart()
    if ab-present and has(s("body")) { pagebreak(weak:true) }
    printbody()
    if (named and ("funding","conflict-of-interest","acknowledgements","author-contributions").any(k=>has(s(k)))) or has(s("ai-disclosure")) {
      pagebreak(weak:true)
      heading[Acknowledgments]
      if named {
        if has(s("acknowledgements")) { s("acknowledgements"); parbreak() }
        pair([Financial support],s("funding"))
        pair([Potential conflicts of interest],s("conflict-of-interest"))
        pair([Manuscript preparation],s("author-contributions"))
      }
      pair([AI disclosure],s("ai-disclosure"))
    }
    field([Data availability],s("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")) { pagebreak(weak:true); refs() }
    if has(s("appendix")) { pagebreak(weak:true); appendices() }
    figurepart()
    tablepart()
    if ("supplementary","supplementary-references").any(k=>has(s(k))) {
      if mode=="complete" { heading[Supplementary material]; supp() }
      else { block(above:8pt)[Submit supplementary material separately.] }
    }
    if has(s("graphical-abstract")) {
      if mode=="complete" { field([Graphical abstract],s("graphical-abstract")) }
      else { block(above:8pt)[The graphical abstract is supplied separately.] }
    }
    if named and has(s("cover-letter")) {
      block(above:8pt)[The cover letter is supplied separately.]
    }
  }
}
