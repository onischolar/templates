#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  let alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let norm-alt(v)=v.replace(regex("[[:space:]]+")," ").replace(regex("^ +| +$"),"")
  let real-alt(c,title)=alt-values(c).filter(a=>a not in (none,"") and norm-alt(a)!=norm-alt(if title==none {""}else{number-text(title)})).dedup()
  let alt-line(c,title)=block(width:100%,above:15.6pt,below:15.6pt,align(left,[*Alt text:* #if real-alt(c,title).len()>0 {real-alt(c,title).join("; ")}else{[Please add a concise figure description distinct from its caption.]}]))
  show: oni-figures
  let s(k)=slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else {k},default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover-letter")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:1.25cm,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"page",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true) and mode in ("main","complete")
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:(..ns)=>if ns.pos().len()==1 {[#ns.pos().first().]}else{ns.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:center+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else {s("bib_manual")}
  }
  let appendices()=context {
    let doc=s("appendix")
    if has(doc) {
      let old=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) {heading[Additional material]}
      doc
      counter(heading).update(old)
    }
  }
  let title-page()={
    set par(first-line-indent:0pt)
    title-top()
    if named {
      for (i,a) in authors.enumerate() {
        [#a.name#if units(a).len()>0 {super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate() {
        [#super(numbering("a",i+1)) #u]
        parbreak()
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:"")))}
      for a in contacts.slice(0,calc.min(contacts.len(),1)) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      for (label,k) in (([Short title],"short_title"),([Study institution],"study_institution"),([Correspondence address],"correspondence_address"), ([Telephone],"correspondence_phone"), ([Manuscript word count],"word_count"), ([Abstract word count],"abstract_word_count"), ([Figures and tables],"figure_table_count"),) {pair(label,g(k))}
    }
  }
  let abs-labs=((("abstract-background", "abstract-objective",),[Aims]), (("abstract-methods","abstract-results"),[Methods and results]), (("abstract-conclusion", "abstract-conclusions",),[Conclusion]),)
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {pair(label,keys.map(s).filter(has).join([ ]))}
    }
    pair([Trial registration],g("trial_registration"))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:15.6pt,below:15.6pt,sticky:true,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image {title;alt-line(item.body,item.title)}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind)={
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has) {v}
      for v in ("tables","figures").map(s).filter(has) {v}
    })
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<text-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location())) {e}
  let record(f)=context {
    art-data(f)
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} #if f.kind==image {[is supplied separately; see Figure Legends after the references. Export Separate figures to view the original.]}else{[follows the references in this manuscript.]}]))
  }
  let raw-record(t)=pdf.artifact({raw-data(t);block(above:6pt)[Unnumbered table follows the references.]})
  let body-art(kind,legend:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (kind==image and has(s("figure-legends"))) {
      pagebreak(weak:true)
      if kind==image {heading(numbering:none)[Figure Legends]}
      for (i,item) in items.enumerate() {
        if not legend and i>0 {pagebreak(weak:true)}
        draw(item,legend:legend)
      }
      if kind==image and has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let methods-notes()={
    field([Ethics approval],s("ethics"),level:2)
    field([Informed consent],s("consent"),level:2)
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
      ([Conclusion],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let discussion-present=indices.at(3)!=none or has(s("discussion"))
    let discussion-added=false
    let content-of(i)={
      s(defs.at(i).at(1))
      if i==1 {methods-notes()}
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      if i in indices and indices.position(v=>v==i)>=4 {
        if not discussion-present and not discussion-added {heading[Discussion];discussion-added=true}
        let n=indices.position(v=>v==i)
        let update=heading(level:2,defs.at(n).first())
        if el.fields().at("label",default:none)!=none {[#update#el.fields().label]}else{update}
      }else{el}
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) and ("ethics","consent","ai-disclosure").any(k=>has(s(k))) {heading[Methods];methods-notes()}
    for i in range(2,defs.len()) {
      if i>=4 and not discussion-present and not discussion-added and has(s(defs.at(i).at(1))) {heading[Discussion];discussion-added=true}
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(level:if i>=4{2}else{1},defs.at(i).first());content-of(i)}
    }
  }
  let supplements()=context {
    let saved=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    for (c,n) in saved {c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
    set math.equation(numbering:"(S1)")
    appendices()
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
    for (c,n) in saved {c.update(n)}
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="abstract-file" {set par(first-line-indent:0pt);abstract-block()}
  else if mode=="graphical-abstract-file" {
    set page(width:18cm,height:11cm,margin:0pt,numbering:none)
    set text(font:latin-sans,size:11pt)
    set par(first-line-indent:0pt)
    show figure.where(kind:image):f=>f.body
    s("graphical-abstract")
  }
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="cover-letter" {
    title-page()
    field([Cover letter],s("cover-letter"))
    field([AI disclosure],s("ai-disclosure"))
    field([Conflict of Interest],if has(s("competing-interests")){s("competing-interests")}else if has(s("conflict-of-interest")){s("conflict-of-interest")}else if g("conflict_status")=="none"{[None declared.]}else{none})
  }
  else {
    title-page()
    if has(meta.title) and ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k))) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {pagebreak(weak:true)}
    if complete {abstract-block()}
    else if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {block(above:8pt)[Text abstract is uploaded as a separate file. Select Export mode → Text abstract.]}
    if not complete and meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    {
      show figure.where(kind:image):set figure(alt:"The figure is supplied separately; its caption is in Figure Legends.")
      show figure.where(kind:table):set figure(alt:"Table is included after the references.")
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:raw-record
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<text-note>]);[(#f.body)]}
      text-body()
      s("tables")
      s("figures")
    }
    field([Data availability],s("data-availability"))
    if named {field([Funding],s("funding"));field([Author contributions],s("author-contributions"));field([CRediT authorship contribution],s("credit"));field([Acknowledgements],s("acknowledgements"))}
    let coi=(s("competing-interests"),s("conflict-of-interest")).filter(has).join([#parbreak()])
    if has(coi){field([Conflict of Interest],coi)}
    else if g("conflict_status")=="none"{field([Conflict of Interest],[None declared.])}
    field([Consent for publication],s("consent-publication"))
    refs()
    body-art(table)
    if not complete {
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):art-data
      s("graphical-abstract")
    }
    body-art(image,legend:not complete)
    if complete and has(s("graphical-abstract")) {pagebreak(weak:true);show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
    else if has(s("graphical-abstract")) {block(above:8pt)[The graphical abstract image is supplied separately from the Graphical abstract export; its caption and Alt text are in Figure Legends.]}
    if ("appendix","supplementary","supplementary-references",).any(k=>has(s(k))) {
      if complete {pagebreak(weak:true);supplements()}
      else {pdf.artifact({show selector(text).or(heading,raw,table,parbreak,math.equation):none;show figure:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<text-note>])};supplements()});block(above:8pt)[Supplementary material is submitted separately. Select Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Cover letter is submitted separately. Select Export mode → Cover letter.]}
    }
  }
}
