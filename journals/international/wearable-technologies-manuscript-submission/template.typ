#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"complete")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"i")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,above:4pt,below:4pt)
  set table(align:left+top,inset:5pt)
  show: oni-figures
  let title()=if has(meta.title){block(width:100%,above:0pt,below:12pt,sticky:true,text(size:17pt,weight:"bold",meta.title))}
  let heading-text(t)=heading(numbering:none,t)
  let section(k,t,required:false)=if has(s(k)) or required{
    heading-text(t)
    if has(s(k)){s(k)}
    parbreak()
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let ident()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    if corr!=none{
      block([*Corresponding author:* #corr.name#if has(corr.at("email",default:"")){[, #corr.email]}])
    }
    for a in authors{
      if has(a.at("orcid",default:"")){block([ORCID (#a.name): #a.orcid])}
    }
    section("author-note",[Author note])
    section("contact-details",[Correspondence])
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading-text([References])
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:11pt,leading:5.5pt,entry-spacing:6pt,hanging-indent:.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for j in range(calc.max(1,cuts.len())){
      let start=if j==0{0}else{cuts.at(j)}
      let end=if cuts.len()>0{cuts.at(j+1,default:pieces.len())}else{pieces.len()}
      let letter=numbering("A",j+1)
      counter(heading).update((j,0))
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let declarations()={
    if named{
      section("acknowledgements",[Acknowledgements])
      section("author-contributions",[Author contributions],required:true)
      heading-text([Financial support])
      if has(s("funding")){s("funding")}
      else if g("funding_status")=="none"{[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]}
    }
    heading-text([Competing interests])
    if has(s(safe("conflicts"))){s(safe("conflicts"))}
    else if named and g("conflict_status")=="none"{[The authors declare none.]}
    section(safe("data-availability"),[Data availability statement])
    section(safe("ethics"),[Ethical standards])
    section(safe("ai-declaration"),[AI declaration])
  }
  let details()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  title()
  if mode=="submission-details"{
    details()
  }else if mode=="supplement"{
    heading-text([Supplementary material])
    s("supplement")
    section("supplement-legends",[Supplementary legends])
    bib()
  }else{
    ident()
    block(g("article_type",d:"Research Article"))
    section("abstract",[Abstract])
    s("body")
    s("tables")
    s("figures")
    appendix()
    declarations()
    bib()
    if mode=="complete"{
      if meta.keywords_list.len()>0{
        pagebreak(weak:true)
        heading-text([Submission details])
        block([*Keywords:* #meta.keywords_list.join("; ")])
      }
      section("supplement",[Supplementary material])
      section("supplement-legends",[Supplementary legends])
    }else if has(s("supplement")) or has(s("supplement-legends")){
      block([Supplementary material is supplied separately.])
    }
  }
}
