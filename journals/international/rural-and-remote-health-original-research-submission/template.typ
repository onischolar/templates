#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:9pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>[#strong(h.body): ]
  show heading.where(level:4):h=>[#strong(emph(h.body)) ]
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:2.7pt,spacing:0pt)
  show figure.caption:set align(left)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:2.7pt,spacing:0pt,first-line-indent:0pt)
  show table.cell:set text(font:("Arial",)+latin-sans,size:9pt)
  set table(stroke:.45pt,inset:3pt)
  set footnote.entry(separator:none)
  let p(label,val)=if has(val){[#strong(label) #val];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe-part(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let contacts()=if named{
    let degrees=m("author_degrees").split(";")
    let positions=m("author_positions").split(";")
    for (i,a) in authors.enumerate(){
      block(width:100%,[#a.name#if a.at("corresponding",default:false){super("*")} #if has(degrees.at(i,default:"")){[, #degrees.at(i)]} #if has(positions.at(i,default:"")){[, #positions.at(i)]}])
      for u in units(a){u;parbreak()}
      if has(a.at("address",default:"")) and a.address not in units(a){p([Address:],a.address)}
      if has(a.at("present_address",default:"")){p([Present address:],a.present_address)}
      if has(a.at("email",default:"")){p([Email:],a.email)}
      if has(a.at("orcid",default:"")){p([ORCID:],a.orcid)}
      if has(a.at("note",default:"")){p([Author note:],a.note)}
    }
    part("author-contacts",[Additional author details])
  }
  let front()={
    p([Article type:],[Original Research])
    title();contacts()
    if named{
      if has(s("support-title")){p([Sources of support:],s("support-title"))}else if has(s("funding")){p([Sources of support:],s("funding"))}
      if has(s("conflict-of-interest")){p([Conflicts of interest:],s("conflict-of-interest"))}
    }else{p([Conflicts of interest:],safe("conflict-of-interest"))}
  }
  let abstract()={
    let parts=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(q=>has(s(q.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{p(l,s(k))}
    }
    if meta.keywords_list.len()>0{p([Key words:],meta.keywords_list.sorted().join(", "))}
  }
  let note-mark(n)=if n<=4{("†","¶","§","‡").at(n - 1)}else{("†","¶","§","‡").at(calc.rem(n - 1,4))* (calc.floor((n - 1)/4)+1)}
  show footnote.entry:f=>context {if not query(<rrh-note>).any(q=>q.value.loc==f.note.location()) and not query(<rrh-hidden-note>).any(q=>q.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("rrh-note").update(0)
    {show footnote:f=>{counter("rrh-note").step();context{let n=note-mark(counter("rrh-note").get().first());[#super(n)#metadata((loc:f.location(),mark:n,body:f.body))<rrh-note>]}};body}
    context for q in query(selector(<rrh-note>).after(start).before(here())){block(width:100%,[ #super(q.value.mark) #q.value.body])}
  }
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt(body,title)={
    let a=alt-values(body).filter(v=>v not in (none,"") and v!=number-text(title)).dedup()
    if a.len()>0{block(width:100%,[*Alt text:* #a.join("; ")])}
  }
  show:oni-figures.with(layout:q=>{
    if q.kind==table{
      q.words
      if q.above{q.captions;v(6pt,weak:true)}
      table-body(q.body)
      if not q.above{v(6pt,weak:true);q.captions}
      if q.note!=none{block(q.note)}
      q.footnotes
    }else{
      oni-figure-layout((..q,note:none,footnotes:none))
      alt(q.body,q.title)
      if q.note!=none{block(q.note)}
      q.footnotes
    }
  })
  let method-extra()={
    if has(safe("ai-methods")){p([AI use in research:],safe("ai-methods"))}
    if has(safe("ethics")){heading(level:2,numbering:none,[Ethics approval]);safe("ethics");parbreak()}
  }
  let body-content()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let index=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
    let end=if index==none{none}else{range(index+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)}
    if index!=none{
      let j=if end==none{nodes.len()}else{end}
      oni-run-in-headings(nodes.slice(0,j).join(),levels:(3,4))
      method-extra()
      oni-run-in-headings(nodes.slice(j).join(),levels:(3,4))
    }else{
      oni-run-in-headings(nodes.join(),levels:(3,4))
      if has(safe("ethics")) or has(safe("ai-methods")){method-extra()}
    }
    s("tables");s("figures")
  }
  let no-text-footnotes(content)={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rrh-hidden-note>]);[ (#f.body)]}
    content
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let appendix()={
    if has(s("appendix")){heading(numbering:none,[Appendix]);s("appendix")}
    part("supplementary",[Supplementary material])
  }
  let review-cover()=if named and has(s("cover-letter")){part("cover-letter",[Cover letter])}
  if mode=="title-page"{front()}
  else if mode=="cover"{review-cover()}
  else if mode=="supplement"{title();appendix();refs()}
  else{
    if named and has(s("cover-letter")){review-cover();pagebreak(weak:true)}
    front();abstract()
    no-text-footnotes(body-content())
    part("knowledge-translation",[Knowledge translation])
    part("key-messages",[Key messages])
    safe-part("reflexivity",[Reflexivity/positionality])
    if named{part("acknowledgements",[Acknowledgements]);part("funding",[Funding statement]);part("author-contributions",[Author contributions])}
    safe-part("ai-disclosure",[AI disclosure statement])
    refs()
    appendix()
  }
}
