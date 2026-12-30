#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let addresses=authors.filter(a=>has(a.at("present_address",default:"")))
  let address-mark(a)={
    let marks=("†","‡","§","‖","¶","#")
    let n=addresses.position(x=>x==a)+if equal.len()>1{1}else{0}
    marks.at(calc.rem(n,marks.len()))*(calc.floor(n/marks.len())+1)
  }
  let lead=if g("spacing",d:"one_and_half")=="double"{10pt}else{5pt}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1.25in,numbering:"1")
  set text(font:("New Computer Modern",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:(amount:15pt,all:true),justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:12pt) if g("line_numbers",d:true) and mode in ("main","main-only","complete")
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4):set text(size:10pt)
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt)
  set table(inset:(x:4pt,y:3pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set footnote(numbering:n=>{let marks=("*","†","‡","§","‖","¶","#"); marks.at(calc.rem(n - 1,marks.len()))*(calc.floor((n - 1)/marks.len())+1)})
  let title()=if has(meta.title){
    block(width:100%,below:14pt,sticky:true,align(center,text(size:17pt,meta.title)))
  }
  let people()=if authors.len()>0{
    block(width:100%,below:6pt,align(center,text(size:12pt,authors.map(a=>[
      #a.name
      #let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if ids.len()>0{super(ids.join(","))}
      #if a in contacts{super("*")}
      #if a in equal and equal.len()>1{super("†")}
      #if a in addresses{super(address-mark(a))}
    ]).join(", ",last:", and "))))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:3pt,align(center,[*Address correspondence to:* #link("mailto:"+a.email,a.email)]))}}
    if equal.len()>1{block(width:100%,below:4pt,align(center,[†These authors contributed equally to this work.]))}
    for a in addresses{block(width:100%,below:3pt,align(center,[#super(address-mark(a)) Present address: #a.present_address]))}
    if has(s("author-note")){s("author-note")}
  }
  let field(k,label,numbered:false,allow:true)=if allow and has(s(k)){
    if numbered{heading(label)}else{heading(numbering:none,outlined:false,label)}
    s(k)
  }
  let abs()=if has(s("abstract")){
    pad(x:12pt,{
      if mode!="complete"{
        show figure:f=>[ (Figures and tables are not permitted in the abstract.)]
        show table:t=>[ (Tables are not permitted in the abstract.)]
        field("abstract",[Abstract])
      }else{field("abstract",[Abstract])}
    })
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let acknowledgements()={
    heading(numbering:none,outlined:false)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    let ak=if named{"ai-declaration"}else{"ai-declaration-blind"}
    field(ak,[AI disclosure])
    let declaration(k,label,allow:true)=if allow{
      heading(level:2,numbering:none,outlined:false,label)
      if has(s(k)){s(k)}
    }
    declaration("author-contributions",[Author Contributions],allow:named)
    declaration(if named{"funding"}else{"funding-blind"},[Funding])
    declaration(if named{"competing-interests"}else{"competing-interests-blind"},[Conflicts of Interest])
    declaration(if named{"data-availability"}else{"data-availability-blind"},[Data Availability])
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary Materials]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supplementary-caption")){s("supplementary-caption")}
  }
  let cover()={
    heading(numbering:none,outlined:false)[Cover letter]
    title()
    if named{
      for a in authors{
        block(width:100%,below:4pt,[#a.name #if a in contacts{text("*")} #units(a).join("; ") #if has(a.at("email",default:"")){a.email} #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}])
      }
    }
    field("cover-letter",[Summary and significance],allow:named)
    field("cover-confirmation",[Submission and authorship statement],allow:named)
    field("suggested-reviewers",[Suggested reviewers],allow:named)
    field("related-paper",[Related manuscripts],allow:named)
    field(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI disclosure])
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{
    show link:it=>if repr(it.dest).starts-with("<oni-ref-"){it.body}else{it}
    title();people();supplement();return
  }
  title();people();abs()
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  field("introduction",[Introduction],numbered:true)
  if has(s("methods")) or has(s("experimental-methods")){
    heading[Materials and Methods]
    if has(s("methods")){s("methods")}
    if has(s("experimental-methods")){s("experimental-methods")}
  }
  if has(s("results")) or has(s("discussion")){
    heading[Results and Discussion]
    if has(s("results")){s("results")}
    if has(s("discussion")){parbreak();s("discussion")}
  }
  field("conclusion",[Conclusion],numbered:true)
  s("body")
  field("ethics-approval",[Ethics approval],allow:named)
  field("ethics-approval-blind",[Ethics approval],allow:not named)
  acknowledgements()
  if has(s("supplementary-note")){field("supplementary-note",[Supplementary Materials])}
  refs()
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  field("figure-legends",[Figure legends])
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let tag(n)=[#numbering("A",counter(heading).get().first())#n]
      set figure(numbering:tag)
      set math.equation(numbering:n=>[(#tag(n))])
      s("appendix")
    }
  }
  if has(s("supplementary-information")) or has(s("supplementary-caption")){
    if mode=="main-only"{block(width:100%,above:8pt,[Supplementary Materials are supplied in a separate file; the references continue from this manuscript.])}
    else{pagebreak(weak:true);supplement()}
  }
  if mode=="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  if mode!="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){block(width:100%,above:5pt,[The cover letter is supplied separately.])}
}
