#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"complete")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover-letter","ack-file")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:18.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if g("line_numbers")==true and mode in ("main","complete")
  show raw:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)):set text(size:12pt,weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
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
    heading(numbering:none,text(size:13pt)[References])
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else {s("bib_manual")}
  }
  let appendices()=context {
    let doc=s("appendix")
    if not has(doc) {return}
    let saved=counter(heading).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    if not parts.any(e=>e.func()==heading and e.depth==1) {heading[Additional material]}
    for el in parts {el}
    counter(heading).update(saved)
  }
  let title-page()={
    if has(meta.title) {block(sticky:true,text(size:12pt,weight:"bold")[Original Article])}
    title-top()
    if named {
      let degrees=g("author_degrees").split(";")
      authors.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false) {text("*")}]).join([, ])
      parbreak()
      for (i,u) in orgs.enumerate() {
        [#super(numbering("a",i+1)) #u]
        parbreak()
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      for (label,k) in (([Correspondence address],"correspondence_address"),([Telephone],"correspondence_phone"),([Fax],"correspondence_fax"),([Main text word count],"word_count"),([Tables],"table_count"),([Figures],"figure_count"),) {pair(label,g(k))}
      field([Conflicts of interest],(s("competing-interests"),s("conflict-of-interest")).filter(has).join([#parbreak()]))
      field([Funding Source],s("funding"))
      pair([Clinical trial registration],g("trial_registration"))
      if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
      field([Abbreviations/Acronyms],s("abbreviations"))
      field([Author contributions],(s("credit"),s("author-contributions")).filter(has).join([#parbreak()]))
      field([Collaborative group members],s("collaborators"))
      if mode=="title-page" {field([Ethics approval],s("ethics"));field([Informed consent],s("consent"));field([Data availability],s("data-availability"))}
    }
  }
  let abs-labs=((("abstract-background",),[Background]),(("abstract-objective",),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions",),[Conclusion]))
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none,text(size:13pt)[Abstract])
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {
        if keys.any(k=>has(s(k))) {pair(label,keys.map(s).filter(has).join([ ]))}
      }
    }
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    title
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind,legend:false)={
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has) {v}
      for v in ("tables","figures").map(s).filter(has) {v}
    })
    if legend {heading(numbering:none)[Figure legends]}
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 and not legend {pagebreak(weak:true)}
      draw(item,legend:legend)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","legends-file","main","complete")
  show footnote.entry:e=>context if not query(<text-note>).any(m=>m.value==e.note.location()) and (mode not in ("figures-file","tables-file","legends-file") or not query(<art-source-note>).any(m=>m.value==e.note.location())) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {[is included automatically in Export mode → Separate figures; captions are available in Figure legends.]} else {[is included automatically in Export mode → Separate tables.]}]))
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>#block(above:6pt)[Unnumbered table is included automatically in Export mode → Separate tables.]])
  let body-art(kind,legend:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (legend and has(s("figure-legends"))) {
      pagebreak(weak:true)
      if legend {heading(numbering:none,text(size:13pt)[Figure legends])}
      for (i,item) in items.enumerate() {
        if not legend and i>0 {pagebreak(weak:true)}
        draw(item,legend:legend)
      }
      if kind==image and has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let methods-notes()={
    field([Ethics approval],if named and has(s("ethics")) {s("ethics")} else {g("anonymous_ethics")},level:2)
    field([Informed consent],if named and has(s("consent")) {s("consent")} else {g("anonymous_consent")},level:2)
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
    let data-present=if named {has(s("data-availability"))} else {has(g("anonymous_data"))}
    let content-of(i)={
      s(defs.at(i).at(1))
      if i==1 {methods-notes()}
      parbreak()
    }
    let primary-start=false
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(level:1,defs.at(i).first());primary-start=true;content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      if el.func()==heading and el.depth==1 and i in indices {
        let n=indices.position(v=>v==i)
        if n>=4 and not discussion-present and not discussion-added {heading[Discussion];discussion-added=true;primary-start=true}
        if n < 4 {primary-start=true}
        let update=heading(level:if n>=4 {2}else{1},numbering:none,defs.at(n).first())
        if el.fields().at("label",default:none)!=none {[#update#el.fields().label]} else {update}
      } else if el.func()==heading and el.depth==1 {
        if not primary-start{heading[Introduction];primary-start=true}
        let update=heading(level:2,numbering:none,el.body)
        if el.fields().at("label",default:none)!=none {[#update#el.fields().label]} else {update}
      } else {
        if el.func()==heading and not primary-start{heading[Introduction];primary-start=true}
        el
      }
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) {methods-notes()}
    for i in range(2,defs.len()) {
      if i>=4 and not discussion-present and not discussion-added and (has(s(defs.at(i).at(1))) or data-present) {heading[Discussion];discussion-added=true}
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(level:if i>=4 {2} else {1},defs.at(i).first());content-of(i)}
    }
  }
  let has-supp=("appendix","supplementary","supplementary-references",).any(k=>has(s(k)))
  let supplements()=context {
    let saved=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    for (c,n) in saved {c.update(0)}
    show figure.where(kind:image): set figure(supplement:[eFigure],numbering:"1")
    show figure.where(kind:table): set figure(supplement:[eTable],numbering:"1")
    set math.equation(numbering:"(E1)")
    appendices()
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
    for (c,n) in saved {c.update(n)}
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="legends-file" {separate-art(image,legend:true)}
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="cover-letter" {title-top();if named {for a in authors.filter(a=>a.at("corresponding",default:false)) {pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))};pair([Correspondence address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"))};field([Cover letter],s("cover-letter"))}
  else if mode=="abstract-portal" {abstract-block()}
  else if mode=="ack-file" {if named {field([Acknowledgment],s("acknowledgements"))}}
  else if mode=="references-file" {refs()}
  else {
    if complete {title-page();pagebreak(weak:true);abstract-block()} else {title-top();if named {authors.map(a=>a.name).join(", ");parbreak();for u in orgs {u;parbreak()}};if abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("abstract")) {block(above:8pt)[The abstract is entered directly in Editorial Manager; use Export mode → Abstract text for portal.]}}
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:raw-record
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<text-note>]);[(#f.body)]}
      text-body()
      if has(s("tables")) {s("tables")}
      if has(s("figures")) {s("figures")}
    }
    field([Data availability],if named and has(s("data-availability")) {s("data-availability")} else {g("anonymous_data")},level:2)
    if complete and named {field([Acknowledgment],s("acknowledgements"))}
    if complete {if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true)};refs()} else if has(s("bibliography")) or has(s("bib_manual")) {block(above:8pt)[References are included automatically in Export mode → References file.]}
    if complete {body-art(table);body-art(image)}
    else if has(s("figure-legends")) {block(above:8pt)[Figure legends are included automatically in Export mode → Figure legends.]}
    if has-supp {
      if complete {pagebreak(weak:true);supplements()}
      else {pdf.artifact({show selector(text).or(heading,raw,table,parbreak,math.equation):none;show figure: none;supplements()});block(above:8pt)[Supplementary content is included automatically in Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Cover letter is included automatically in Export mode → Cover letter.]}
    }
  }
}
