#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(if meta.is_blind and k=="ai-disclosure"{"ai-disclosure-blind"}else{k},default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","initial","complete","title-page","cover-letter")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:8.7pt+12pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {[*#label:* #value];parbreak()}
  let title-top()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendices()=context {
    let doc=s("appendix")
    if not has(doc) {return}
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1) {heading[Additional material]}
    for el in parts {
      if el.func()==heading and el.depth==1 {
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
        el
      } else {
        let n=calc.max(arm,1)
        set figure(numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
    for (c,n) in saved {c.update(n)}
  }
  let title-page()={
    title-top()
    if named {
      let degrees=g("author_degrees").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) {[, #degree]}#if units(a).len()>0 and true {super(units(a).map(u=>numbering("1",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
        if has(a.at("address",default:"")) {a.address;parbreak()}
      }
      for (i,u) in orgs.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      for (label,k) in (([Correspondence address],"correspondence_address"), ([Telephone],"correspondence_phone"), ([Main text word count],"word_count"), ([Abstract word count],"abstract_word_count"), ([Reference count],"reference_count"), ([Figures and tables],"figure_table_count"), ([Videos],"video_count"), ([Supplemental files],"supplement_count"),) {pair(label,g(k))}
      for (label,k) in (([Data availability],"data-availability"),) {field(label,s(k))}
    }
  }
  let abs-labs=((("abstract-background", "abstract-objective",),[Objective]), (("abstract-methods",),[Methods]), (("abstract-results",),[Results]), (("abstract-conclusion", "abstract-conclusions",),[Conclusions]),)
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {pair(label,keys.map(s).filter(has).join([ ]))}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>])
  let draw(item,legend:false,proof:false)={
    set footnote(numbering:"a") if item.kind==table
    if item.kind==table {counter(footnote).update(0)}
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image and not proof {title}
    if item.kind==image and proof and item.n!=none {block(width:100%,below:5pt,[#item.supplement #numbering(item.numbering,item.n)])}
    if item.kind==image and not proof {alt-line(item.alt)}
    if item.translated!=none and not proof {block(item.translated)}
    if item.note!=none and not proof {block(item.note)}
    if not proof {item.footnotes}
  }
  let separate-art(kind)={
    set footnote(numbering:"a") if kind==table
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has) {v}
      for v in ("tables","figures").map(s).filter(has) {v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if (mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location())) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {if mode=="initial" {[is included after the figure legends.]} else {[is supplied separately; the legend follows the references.]}} else {if mode=="initial" {[follows the figure legends.]} else {[is supplied in a separate tables file.]}}]))
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>#block(above:6pt)[Unnumbered table is supplied in a separate tables file.]])
  let body-art(kind,legend:false,proof:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (legend and has(s("figure-legends"))) {
      pagebreak(weak:true)
      if legend {heading(numbering:none)[Figure legends]}
      for (i,item) in items.enumerate() {
        if not legend and i>0 {pagebreak(weak:true)}
        set par(leading:8.7pt) if legend
        draw(item,legend:legend,proof:proof)
      }
      if legend and has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let methods-notes()={
    if named {field([Ethics approval],s("ethics"),level:2);field([Informed consent],s("consent"),level:2)}
    field([AI disclosure],s("ai-disclosure"),level:2)
  }
  let text-body()={
    let body=s("body")
    let parts=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Limitations],"limitations",([Limitations],[LIMITATIONS])),
      ([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={
      s(defs.at(i).at(1))
      if i==1 {methods-notes()}
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) and ((named and ("ethics","consent").any(k=>has(s(k)))) or has(s("ai-disclosure"))) {heading[Methods];methods-notes()}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
  }
  let has-supp=("supplementary", "supplementary-references", "appendix",).any(k=>has(s(k)))
  let supplements()={
    appendices()
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="cover-letter" {
    title-top()
    if named {
      for a in authors.filter(a=>a.at("corresponding",default:false)) {pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
    }
    field([Cover letter],s("cover-letter"));field([AI disclosure],s("ai-disclosure"))}
  else {
    title-page()
    if has(meta.title) and ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k))) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {pagebreak(weak:true)}
    abstract-block()
    {
      show figure.where(kind:image):f=>if complete {f} else {record(f)}
      show figure.where(kind:table):f=>if complete {f} else {record(f)}
      show table:t=>if complete {t} else {raw-record(t)}
      text-body()
    }
    if named {field([Acknowledgments],s("acknowledgements"))}
    if named {field([Funding],s("funding"))}
    if named {field([Disclosure of Potential Conflicts of Interest],s("conflict-of-interest"))}
    if named {field([Competing interests],s("competing-interests"))}
    if named {field([Author Contributions],s("author-contributions"))}
    if named {field([CRediT],s("credit"))}
    if not complete and has(s("tables")) {show figure.where(kind:table):art-data;show table:raw-data;s("tables")}
    if not complete and has(s("figures")) {
      show figure.where(kind:image):art-data
      s("figures")
    }
    refs()
    if not complete {body-art(image,legend:true)}
    if complete {field([Figure legends],s("figure-legends"))}
    field([Video captions],s("video-legends"))
    if complete or mode=="initial" {
      if mode=="initial" {body-art(table)}
      s("tables")
    } else if has(s("tables")) {block(above:8pt)[Additional tables are supplied in a separate tables file.]}
    if complete {field([Figures],s("figures"))}
    if has-supp {
      if complete {supplements()}
      else {block(above:8pt)[Supplementary content is supplied separately.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[The cover letter is supplied separately.]}
    }
  }
}
