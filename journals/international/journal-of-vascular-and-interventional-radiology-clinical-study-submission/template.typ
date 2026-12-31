#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover-letter","revision","disclosure-file")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:3cm,numbering:none,number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:1.25cm,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:center+top,inset:4pt,stroke:none)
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
    set par(first-line-indent:0pt)
    title-top()
    pair([Article type],[Clinical Study])
    pair([Manuscript word count],g("word_count"))
    if named {
      for (i,a) in authors.enumerate() {
        [#a.name#if units(a).len()>0 {super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(numbering("a",i+1)) #u];parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:"")))}
      for a in contacts.slice(0,calc.min(contacts.len(),1)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
      }
      pair([Correspondence address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Trial registration],g("trial_registration"))
      pair([Previous presentation],g("prior_presentation"))
      pair([IRB institution and protocol],s("ethics"))
      pair([Acknowledgments],s("acknowledgements"))
      field([Study sponsor checklist and roles],s("sponsor-details"))
      pair([Funding],s("funding"))
      pair([Conflict of interest],(s("competing-interests"),s("conflict-of-interest")).filter(has).join([#parbreak()]))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let abs-labs=(((("abstract-background","abstract-objective"),[Purpose]), (("abstract-methods",),[Materials and Methods]), (("abstract-results",),[Results]), (("abstract-conclusion","abstract-conclusions"),[Conclusion]),))
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {pair(label,keys.map(s).filter(has).join([ ]))}
    }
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
    if item.kind==image {title}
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
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","legends-file")
  show footnote.entry:e=>context if (mode not in ("figures-file","tables-file","legends-file") or not query(<art-source-note>).any(m=>m.value==e.note.location())) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {[#if complete {[follows the references with its legend.]} else {[is supplied separately; see Figure Legends after the references. Choose Export mode → Separate figures to view the original.]}]}else{[#if complete {[follows the references.]} else {[is supplied separately. Choose Export mode → Table proof to view the table.]}]}]))
  }
  let raw-record(t)=pdf.artifact({raw-data(t);block(above:6pt)[#if complete {[Unnumbered table follows the references.]} else {[Unnumbered table is supplied separately. Choose Export mode → Table proof.]}]})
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
  }
  let text-body()={
    let body=s("body")
    let parts=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Materials and Methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Limitations],"limitations",([Limitations],[LIMITATIONS])),
      ([Conclusion],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])),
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
    if indices.at(1)==none and not has(s("methods")) and ("ethics","consent").any(k=>has(s(k))) {heading[Methods];methods-notes()}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
  }
  let supplements()=context {
    let saved=(counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    for (c,n) in saved {c.update(0)}
    appendices()
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
    set math.equation(numbering:"(S1)")
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
    for (c,n) in saved {c.update(n)}
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="legends-file" {separate-art(image,legend:true)}
  else if mode=="supplement" {
    set page(numbering:"1")
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true)
    title-top();supplements();refs()
  }
  else if mode=="highlights-file" {title-top();field([Research Highlights],s("research-highlights"))}
  else if mode=="disclosure-file" {title-top();if named {field([Conflict of interest disclosures],s("convey-disclosure"))}}
  else if mode=="cover-letter" {title-top();field([Cover letter],s("cover-letter"))}
  else {
    if named {title-page();pagebreak(weak:true)}
    set page(numbering:"1",number-align:bottom+center)
    counter(page).update(1)
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true)
    if not named {title-top()}
    let has-abs=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k))))
    if has-abs {abstract-block()}
    if ("body","introduction","methods","results","discussion","limitations","conclusions","ethics","consent","appendix","figures","tables").any(k=>has(s(k))) {
      pagebreak(weak:true)
      show figure.where(kind:image):set figure(alt:"Figure supplied separately; the caption is after the references.")
      show figure.where(kind:table):set figure(alt:"Table is supplied separately.")
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:raw-record
      text-body()
      s("tables")
      s("figures")
    }
    if named {field([Author contributions],s("author-contributions"));field([CRediT authorship contribution statement],s("credit"))}
    field([Data availability],s("data-availability"))
    if not named {field([Conflict of interest],s("competing-interests"))}
    field([Consent for publication],s("consent-publication"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    refs()
    if complete {body-art(table)}
    body-art(image,legend:not complete)
    for (k,heading-label,mode-label) in (("research-highlights",[Research Highlights],[Research Highlights]),("convey-disclosure",[Conflict of interest disclosures],[Conflict disclosure])) {
      if has(s(k)) and (k!="convey-disclosure" or named) {
        if complete {pagebreak(weak:true);field(heading-label,s(k))}
        else {block(above:8pt)[#heading-label supplied separately. Select Export mode → #mode-label.]}
      }
    }
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))) {
      if complete {pagebreak(weak:true);supplements()}
      else {block(above:8pt)[Supplementary material is submitted separately. Select Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Cover letter is submitted separately. Select Export mode → Cover letter.]}
    }
  }
}
