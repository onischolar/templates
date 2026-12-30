#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:612pt,height:808pt,margin:(top:36.85pt,bottom:36.85pt,x:42.55pt),numbering:"1",number-align:bottom+center)
  set text(font:("Palatino Linotype",)+latin-serif,size:9.5pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:8.35pt,all:false),justify:true,leading:12.35pt,spacing:12.35pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,above:8pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:9.5pt,weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let letter-table-note = true
  show footnote.entry: e => context {
    if not query(<jicv-table-note>).any(m => m.value.loc == e.note.location()) { e }
  }
    let table-body(body) = context {
      let start = here()
      counter("jicv-table-note").update(0)
      {
        show footnote: f => {
          counter("jicv-table-note").step()
          context {
            let mark = numbering("a", counter("jicv-table-note").get().first())
            [#super(mark)#metadata((loc:f.location(), mark:mark, body:f.body))<jicv-table-note>]
          }
        }
        body
      }
      context {
        let notes = query(selector(<jicv-table-note>).after(start).before(here()))
        for m in notes { block(width:100%, above:4pt, text(size:8pt)[#super(m.value.mark) #m.value.body]) }
        if notes.len()>0 { counter(footnote).update(n=>calc.max(0,n - notes.len())) }
      }
    }
  show: oni-figures.with(layout: p => if p.kind == table {
      p.words
      if p.above { p.captions; v(5pt, weak:true) }
      table-body(p.body)
      if not p.above { v(5pt, weak:true); p.captions }
      if p.note != none { block(width:100%, above:4pt, p.note) }
      p.footnotes
    } else { oni-figure-layout(p) })
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,text(hyphenate:false,font:("Gill Sans MT",)+latin-sans,size:if mode=="title-page"{20pt}else{18pt},weight:"bold",meta.title))}
  let identity()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(left,authors.map(a=>[
        #a.name#let ids=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1))
        #if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}
        #if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
    }
    if has(s("author-note")){s("author-note");parbreak()}
    if has(s("group-authors")){block([*Collaborative author group:* #s("group-authors")])}
  }
  let part(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=part(if named{k}else{k+"-blind"},label)
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.5pt,leading:12.35pt,entry-spacing:0pt)}else{s("bib_manual")}
  }
  let front()={
    set text(font:("Calibri",)+latin-sans,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if has(s("abstract")){
      {
        show figure:f=>if mode=="main"{block([Figures and tables are not accepted in the abstract. See the complete proof for this item.])}else{f}
        show table:t=>if mode=="main"{block([Tables are not accepted in the abstract. See the complete proof for this item.])}else{t}
        show footnote:f=>if mode=="main"{[ (#f.body — footnotes are not accepted in the abstract)]}else{f}
        block([*ABSTRACT:* #s("abstract")])
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*KEYWORDS:* #meta.keywords_list.join(", ")])}
  }
  let main-body()={s("body");s("tables");s("figures")}
  let appendix()={
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    let nodes=doc.at("children",default:(doc,))
    let count=nodes.filter(e=>e.func()==heading and e.depth==1).len()
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #if count>1{numbering("A",ns.pos().first())}]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
        e
      }
    }
  }
  let marker(r)=[#if has(r.n){strong[Fig. #r.n.] ;[ ]}#r.title]
  let capture(doc,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let r=(n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes})
      pdf.artifact([#metadata(r)<jicv-figure>])
      if not source-only{
        block(width:100%,above:6pt,below:5pt)[#marker(r) Original image supplied separately.]
        if has(r.translated){r.translated}
        if has(r.note){r.note}
        if has(r.footnotes){r.footnotes}
      }
    }
    if source-only{
      show table:none
      show figure.where(kind:table):none
      show selector(text).or(heading,raw,quote,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jicv-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if not query(<jicv-note>).any(m=>m.value==e.note.location()){e}
  let figures()=context{
    for (i,r) in query(<jicv-figure>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,r.body)
      block(width:100%,above:6pt,marker(r))
      if has(r.translated){r.translated};if has(r.note){r.note};if has(r.footnotes){r.footnotes}
    }
    part("figure-legends",[Figure legends])
  }
  let disclosures()={
    if named{
      if has(s("funding")){part("funding",[Funding])}
      else if g("no_funding",d:false){heading(numbering:none)[Funding];[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
      part("author-contributions",[Author contributions])
    }
    safe("ethics-approval",[Ethics approval])
    safe("consent",[Consent])
    safe("data-availability",[Data availability])
    let ck=if named{"competing-interests"}else{"competing-interests-blind"}
    if has(s(ck)){part(ck,[Declaration of competing interest])}
    else if named and g("no_competing_interests",d:false){heading(numbering:none)[Declaration of competing interest];[The authors declare no competing interests.]}
    safe("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    part("supplementary",[Supplementary material])
  }
  let title-page()={
    set text(font:("Calibri",)+latin-sans,size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    block(upper(str(g("article_type",d:"Research article"))))
    title()
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    identity()
    heading(numbering:none)[Replication and data sharing]
    s("replication-data")
    heading(numbering:none)[Author contributions]
    s("author-contributions")
    part("acknowledgements",[Acknowledgements]);part("funding",[Funding])
    if not has(s("funding")) and g("no_funding",d:false){heading(numbering:none)[Funding];[No specific funding was received.]}
    heading(numbering:none)[Declaration of competing interest]
    if has(s("competing-interests")){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors have no competing interests to declare that are relevant to the content of this article.]}
    part("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
    part("ethics-approval",[Ethics approval]);part("consent",[Consent]);part("data-availability",[Data availability])
    heading(numbering:none)[Author biography]
    s("biography")
  }
  if mode=="title-page"{if named{title-page()}else{title()};return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter")};return}
  if mode=="highlights"{title();part("highlights",[Highlights]);return}
  if mode=="graphical-abstract"{set page(width:130mm,height:50mm,margin:0pt,numbering:none);show figure.where(kind:image):it=>it.body;show image:set image(width:130mm,height:50mm,fit:"contain");s("graphical-abstract");return}
  if mode=="figures"{capture({front();main-body();appendix()},source-only:true);figures();return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="complete" and named{title-page();pagebreak(weak:true)}
  title()
  if mode=="main" and named{identity();part("replication-data",[Replication and data sharing]);disclosures();part("acknowledgements",[Acknowledgements]);part("biography",[Author biography])}
  front()
  columns(2,gutter:22pt,{
    main-body()
    appendix()
    part("figure-legends",[Figure legends])
    part("supplementary-note",[Electronic Supplementary Material])
    refs()
  })
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if has(s("highlights")){pagebreak(weak:true);part("highlights",[Highlights])}
    if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block([Electronic supplementary material is supplied separately.])}
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
