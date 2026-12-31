#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named = not meta.is_blind and mode in ("main", "complete", "title-page", "cover-letter",)
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>{show text:upper;it}
  show heading.where(level:3):set text(weight:"regular")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)):set text(size:12pt,weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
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
    if has(meta.title) {block(sticky:true,text(size:12pt,weight:"bold")[Original research])}
    title-top()
    if named {
      authors.map(a=>[#a.name#if units(a).len()>0 {super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false) {text("*")}]).join([, ])
      parbreak()
      orgs.enumerate().map(((i,u))=>[#super(numbering("a",i+1)) #u]).join(parbreak())
      parbreak()
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let first=authors.find(a=>has(a.at("email",default:"")) );if first!=none{corr=(first,)}}
      for a in corr {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],a.at("address",default:""))
        pair([Present address],a.at("present_address",default:""))
      }
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])};if has(a.at("present_address",default:"")) and a not in corr{pair([Present address],[#a.name: #a.present_address])}}
      for (label,k) in (([Correspondence address],"correspondence_address"), ([Telephone],"correspondence_phone"), ([Main text word count],"word_count"),) {pair(label,g(k))}
    }
  }
  let abs-labs=((("abstract-objective","abstract-background"),[Objective]),(("abstract-design",),[Design]),(("abstract-setting",),[Setting]),(("abstract-participants",),[Patients]),(("abstract-interventions",),[Interventions]),(("abstract-outcomes",),[Main outcome measures]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abstract-block()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none,text(size:13pt)[Abstract])
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abs-labs {pair(label,keys.map(s).filter(has).join([ ]))}
    }
    if not meta.is_blind{pair([Trial registration],g("trial_registration"))}
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if item.kind==table {set par(leading:1.8pt,spacing:1.8pt);item.body} else {align(center,item.body)}
    if item.kind==image {title}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  let body-art(kind,fresh:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    for (i,item) in items.enumerate() {
      if fresh or i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:if fresh {0pt} else {8pt},s("figure-legends"))}
  }
  let methods-notes()={field([Ethics approval],s("ethics"),level:2);field([Informed consent],s("consent"),level:2);field([AI disclosure],s("ai-disclosure"),level:2);field([Patient and public involvement],s("patient-involvement"),level:2)}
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
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i);if i==1{methods-notes()}}
    }
    let in-methods=false
    for (i,el) in parts.enumerate() {
      if el.func()==heading and el.depth==1{if in-methods{methods-notes()};in-methods=i==indices.at(1)}
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if in-methods{methods-notes()}
    if indices.at(1)==none and not has(s("methods")) {methods-notes()}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i)}
    }
  }
  let collect-body()={text-body();s("tables");s("figures")}
  let separate-art(kind)={
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      collect-body()
      appendices()
    })
    body-art(kind)
  }
  let has-supp=("supplementary", "supplementary-references",).any(k=>has(s(k)))
  let supplements()={
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page" {title-page()}
  else if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="graphical-abstract" {
    show figure.where(kind:image):f=>f.body
    s("graphical-abstract")
  }
  else if mode=="cover-letter" {title-top();field([Cover letter],s("cover-letter"))}
  else {
    title-page()
    abstract-block()
    let key-heads=("key-known","key-adds","key-implications").any(k=>has(s(k))) or ("body","introduction","methods","results").any(k=>has(s(k)))
    if key-heads {heading(numbering:none)[Key messages]}
    for (label,key) in (([What is already known on this topic],"key-known"),([What this study adds],"key-adds"),([How this study might affect research, practice or policy],"key-implications")) {if key-heads{heading(level:2,numbering:none,label);s(key);parbreak()}}
    {
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      collect-body()
    }
    if not meta.is_blind {
      field([Acknowledgement],s("acknowledgements"))
      field([Conflict of Interest Statement],(s("competing-interests"),s("conflict-of-interest")).filter(has).join([#parbreak()]))
      field([Funding Sources],s("funding"))
      field([Author Contributions],(s("credit"),s("author-contributions")).filter(has).join([#parbreak()]))
      for (label,key) in (([Data availability statement],"data-availability"),([Patient consent for publication],"consent-publication"),([Guarantor],"guarantor"),([Collaborative group members],"collaborators")) {field(label,s(key))}
    }
    refs()
    body-art(table,fresh:true)
    body-art(image,fresh:true)
    appendices()
    if has-supp {
      if complete {supplements()}
      else {block(above:8pt)[Supporting material accompanies this manuscript as a separate supplementary file.]}
    }
    if has(s("graphical-abstract")) {
      if complete {
        show figure.where(kind:image):f=>f.body
        field([Graphical abstract],s("graphical-abstract"))
      }
      else {block(above:8pt)[The graphical abstract is supplied separately.]}
    }
    if has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[The cover letter is supplied separately.]}
    }
  }
}
