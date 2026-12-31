#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:1cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:84.2pt,bottom:72pt,left:72pt,right:22.6pt),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:1):h=>block(width:100%,above:13.8pt,below:6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,strong([
    #if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering): ]}#it.body
  ])))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:5pt)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.captions!=none{p.captions;v(6pt,weak:true)}
    p.body
    if p.note!=none{block(width:100%,above:4pt,align(center,text(size:10pt,p.note)))}
    p.footnotes
  })
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:4pt)
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,strong(meta.title)))}
  let section(label,k)=if present(k){heading(level:2,numbering:none,label);s(k);parbreak()}
  let identity(include-bios:false)=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=("position","department","location","address","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)+aff
      block(width:100%,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}#if details.len()>0{[ — #details.join("; ")] }])
    }
    if present("contact-details"){block([#strong[Contact details:] #s("contact-details")])}
    if present("present-address"){block([#strong[Present address:] #s("present-address")])}
    if include-bios and present("author-bios"){heading(numbering:none)[ABOUT THE AUTHORS];s("author-bios");parbreak()}
  }
  let parts=(("abstract-purpose","Purpose"),("abstract-design-methodology-approach","Design/Methodology/Approach"),("abstract-findings","Findings"),("abstract-originality","Originality/Value"),("abstract-research-limitations","Research Limitations/Implications"),("abstract-practical-implications","Practical Implications"),("abstract-social-implications","Social Implications"))
  let abstract()={
    heading(numbering:none)[ABSTRACT]
    if present("abstract"){s("abstract");parbreak()}
    for (i,pair) in parts.enumerate(){
      let (k,lab)=pair
      if i < 5 or present(k){block(width:100%,[#strong(lab) — #s(k)]);parbreak()}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords] — #meta.keywords_list.sorted().join(", ")])}
    if has(g("article_classification")){block(width:100%,[#strong[Article Classification] — #g("article_classification")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[REFERENCES]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let declarations()={
    if named or ("ethics-blind","ai-declaration-blind","data-availability-blind","disclaimer").any(present) or g("data_status")=="none"{heading(numbering:none)[DECLARATION]}
    if named{
      heading(level:2,numbering:none)[CRediT Authorship Contribution Statement]
      if present("author-contributions"){s("author-contributions");parbreak()}
      heading(level:2,numbering:none)[Declaration of Competing Interest]
      if present("conflicts"){s("conflicts");parbreak()}
      heading(level:2,numbering:none)[Acknowledgement]
      if present("acknowledgements"){s("acknowledgements");parbreak()}
      if present("funding"){block([#strong[Funding:] #s("funding")])}
      if present("previous-work"){block([#strong[Prior work:] #s("previous-work")])}
      heading(level:2,numbering:none)[Ethical Statement]
      if present("ethics"){s("ethics");parbreak()}
      section("AI use disclosure","ai-declaration")
      section("Permissions","permissions")
      section("Consent","consent")
      section("Trial registration","trial-registration")
      heading(level:2,numbering:none)[Data Availability]
      if present("data-availability"){s("data-availability")}else if g("data_status")=="none"{[None.]};parbreak()
    }else{
      section("Ethical Statement","ethics-blind")
      section("AI use disclosure","ai-declaration-blind")
      section("Data Availability","data-availability-blind")
      if g("data_status")=="none" and not present("data-availability-blind"){heading(level:2,numbering:none)[Data Availability];[None.]}
    }
    if named or present("disclaimer"){heading(level:2,numbering:none)[Disclaimer];if present("disclaimer"){s("disclaimer");parbreak()}}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{none})
        show heading.where(level:1):h=>block(width:100%,above:13.8pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="author-details"{
    title();identity(include-bios:true);if named{declarations()}
  }else if mode=="cover-letter"{
    if named{title();s("cover-letter")}
  }else{
    title()
    if named{identity(include-bios:mode=="complete")}
    abstract()
    s("body");s("figures");s("tables")
    section("Notes","notes")
    refs();declarations();appendix()
    section("Supporting information","supplement")
    if named and mode=="complete"{section("Cover letter","cover-letter")}
    else if named and present("cover-letter"){block([The cover letter is supplied separately.])}
    if named and mode!="complete" and present("author-bios"){block([Author biographies are supplied in the separate author details file.])}
  }
}
