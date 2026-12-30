#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let identity()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[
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
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let front()={
    part("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let main-body()={s("body");s("tables");s("figures")}
  let appendix()={
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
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
      pdf.artifact([#metadata(r)<abiotech-figure>])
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
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<abiotech-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if not query(<abiotech-note>).any(m=>m.value==e.note.location()){e}
  let figures()=context{
    for (i,r) in query(<abiotech-figure>).map(m=>m.value).enumerate(){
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
  if mode=="title-page"{title();identity();return}
  if mode=="figures"{capture({s("abstract");main-body();appendix()},source-only:true);figures();return}
  if mode=="supplement"{title();supplement();refs();return}
  title();identity()
  if mode=="main"{capture({front();main-body();appendix()})}else{front();main-body();appendix()}
  part("figure-legends",[Figure legends])
  part("supplementary-note",[Supplementary materials])
  disclosures()
  part("acknowledgements",[Acknowledgements],allow:named)
  refs()
  if mode=="complete"{if has(s("supplementary")){pagebreak(weak:true);supplement()}}
  else if has(s("supplementary")){block(width:100%,above:8pt)[Supplementary materials are supplied separately.]}
}
