#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }

  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context{grid(columns:(1fr,auto),align:(left,right),upper(meta.at("running_title",default:"")),counter(page).display())})
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else if has(s("bib_manual")){s("bib_manual")}
  }
  let declarations()={
    if has(s("credit")){if mode=="complete"{field([CRediT],s("credit"))}else{[CRediT author contributions are entered in the submission system. Select Export mode → Complete review copy to see the supplied text.]}}
    field([Author contributions],s("author-contributions"))
    field([Acknowledgements],s("acknowledgements"))
    field([Funding],s("funding"))
    field([Declaration of competing interests],s("conflict-of-interest"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
  }
  let titlepage()={
    set par(first-line-indent:0pt)
    v(3em)
    if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
    let degrees=meta.at("author_degrees",default:"").split(";")
    for (i,a) in authors.enumerate() {
      align(center,[#a.name#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}])
      for u in units(a){align(center,u)}
      parbreak()
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      pair([Corresponding author],a.name)
      pair([Email],a.at("email",default:""))
    }
    pair([Correspondence address],meta.at("correspondence_address",default:""))
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    set par(leading:15.6pt,spacing:15.6pt)
    let groups=(([Objective],("abstract-objective",)),([Methods],("abstract-methods",)),([Results],("abstract-results",)),([Conclusions],("abstract-conclusions",)))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    set par(first-line-indent:(amount:.5in,all:true))
    if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
    if has(s("introduction")){s("introduction");parbreak()}
    if has(s("methods")) or has(s("ethics")) or has(s("consent")) or has(s("data-availability")) {heading(numbering:none)[Methods];s("methods");parbreak()}
    field([Ethical approval],s("ethics"),level:2)
    field([Informed consent],s("consent"),level:2)
    field([Data availability],s("data-availability"),level:2)
    if has(s("body")){
      show heading.where(level:1):it=>if it.body==[Introduction]{[]}else{it}
      oni-run-in-headings(s("body"))
    }
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
  }
  let capture-art(body,only:false,notice:true)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only and notice {[#f.supplement #if num!=none {num} #if mode=="complete"{[appears after References.]}else if f.kind==table{[is supplied separately. Select Export mode → Separate tables.]}else{[is supplied separately. Select Export mode → Separate figures.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>#if not only and notice {[#if mode=="complete" {[Unnumbered table appears after References.]}else{[Unnumbered table is supplied separately. Select Export mode → Separate tables.]}]}])
    if only {
      show text:none
      show raw:none
      show quote:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:if legends {3pt}else{5pt},sticky:kind==table or legends,[#strong[#item.supplement #item.num] #if item.title!=none {linebreak();emph(item.title)}])}
      if legends {caption}else if kind==table {caption;item.body}else if mode=="figures"{if item.num!=none{block([#item.supplement #item.num])};align(center,item.body)}else{align(center,item.body);caption}
      if kind==image and legends {alt-line(item.body,item.title)}
      if legends or kind==table {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let parts=if doc.func()==[].func(){doc.children}else{(doc,)}
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{let n=nums.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:[Appendix])
    let k=0
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    reset()
    for part in parts{
      if part.func()==heading and part.depth==1{k+=1;reset();part}
      else{
        let i=calc.max(k,1)
        set figure(numbering:n=>numbering("A.1",i,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i,n))])
        part
      }
    }
    parbreak()
  }
  let supplement()={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art(body-part(),only:true)
    capture-art(if mode=="figures"{s("figures")}else{s("tables")},notice:false)
    if mode=="figures"{replay(image)}
    else{replay(table);field([Table legends],s("table-legends"))}
  }else{
    if named{titlepage()}else if has(meta.title){block(width:100%,strong(meta.title))}
    if named and (has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract-part()
    if ("introduction","methods","ethics","consent","data-availability","body","results","discussion","conclusions").any(k=>has(s(k))){
      pagebreak(weak:true)
      capture-art(body-part())
    }
    capture-art({s("figures");s("tables")})
    if not meta.is_blind{declarations()}
    else{field([Funding],s("funding"));field([Declaration of competing interests],s("conflict-of-interest"))}
    refs()
    context{if query(<submission-art>).len()>0 or has(s("figure-legends")) or has(s("table-legends")){heading(numbering:none)[Figure legends]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if mode=="complete"{replay(table);replay(image)}
    if has(s("appendix")){
      pagebreak(weak:true)
      appendix()
    }
    if has(s("table-legends")){if mode=="complete"{field([Table legends],s("table-legends"))}else{block(width:100%)[Table legends are included in the separate table file. Select Export mode → Separate tables.]}}
    if has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
