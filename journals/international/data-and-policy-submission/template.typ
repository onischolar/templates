#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show: oni-figures

  let titleline(t:meta.title)=if has(t){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",t))}
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named{
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
    let units=authors.map(aff).flatten().dedup()
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for u in aff(a){block(u)}
      let fields=(a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("phone",default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if not authors.any(a=>a.at("corresponding",default:false)){
      let first=authors.find(a=>has(a.at("email",default:"")))
      if first!=none{block([Corresponding author: #first.name])}
    }
    section("Author note","author-note")
    section("Contact details","contact-details")
  }
  let front()={
    let label=(research:"Research Article",commentary:"Commentary",translational:"Translational Article").at(g("article_type",d:"research"),default:"Research Article")
    block(text(style:"italic",label))
    titleline()
    identity()
    section("Abstract","abstract")
    heading(numbering:none)[Policy Significance Statement]
    if has(g("policy_significance")){g("policy_significance");parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let required(label,k,fallback:none)={
    heading(numbering:none,label)
    let key=if named{k}else{k+"-blind"}
    if has(s(key)){s(key)}
    else if fallback!=none{fallback}
    parbreak()
  }
  let declarations()={
    if named{
      section("Acknowledgments","acknowledgements")
      section("AI use disclosure","ai-declaration")
      section("Author contributions","author-contributions")
      section("Ethics","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
    }else{section("AI use disclosure","ai-declaration-blind")}
    required([Data Availability Statement],"data-availability")
    required([Funding Statement],"funding",fallback:if g("funding_status")=="none"{[This work received no specific grant from any funding agency, commercial or not-for-profit sectors.]})
    required([Competing Interests],"conflicts",fallback:if g("conflict_status")=="none"{[The author(s) declare none.]})
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let ap=s("appendix")
    if not has(ap){return}
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      pagebreak(weak:true)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="cover"{
    titleline(t:[Cover letter])
    titleline()
    identity()
    if named{s("cover-letter");section("AI use disclosure","ai-declaration")}
  }else if mode=="supplement"{
    titleline(t:[Supplementary material])
    titleline()
    s("supplement")
    refs()
  }else{
    front()
    s("body")
    s("tables")
    s("figures")
    declarations()
    refs()
    appendix()
    if mode=="review-copy"{section("Supplementary material","supplement")}
    else if has(s("supplement")){block(emph[Supplementary material is supplied separately.])}
  }
}
