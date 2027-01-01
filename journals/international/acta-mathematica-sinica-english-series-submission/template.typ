#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let authors=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
  let affiliation(a)=if units(a).len()>0{units(a).join("; ")}else{a.at("affiliation",default:"")}
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  let safe(k)=s(if blind{k+"-blind"}else{k})
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,header:if has(m("running_title")) and mode in ("main","complete"){align(center,text(size:9pt,m("running_title")))}else{none})
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:6pt,justify:true,first-line-indent:(amount:1em,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title-only()=if has(m("title")){block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",m("title"))))}
  let front()={
    title-only()
    {
      set par(first-line-indent:0pt,justify:false)
      for a in authors{
        block(width:100%,sticky:true,align(center,strong([#a.at("name",default:"")#if a in contacts{super("*")} ])))
        let details=(affiliation(a),a.at("address",default:""),a.at("email",default:""),if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has).dedup()
        if details.len()>0{block(width:100%,below:5pt,align(center,details.join([; ])))}
      }
    }
  }
  let abstract-part()={
    if has(s("abstract")){field("Abstract",s("abstract"))}
    let kw=m("keywords_list",default:())
    if kw.len()>0{field("Keywords",kw.join("; "))}
    field("Mathematics Subject Classification 2010",m("msc"))
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
    else{s("bib_manual")}
  }
  let correspondence-sheet()={
    title-only()
    heading(numbering:none)[Corresponding author information]
    for a in contacts{
      field("Name:",a.name)
      let addr=if has(m("correspondence_address")){m("correspondence_address")}else{a.at("address",default:affiliation(a))}
      field("Address:",addr)
      field("Email:",a.at("email",default:""))
    }
    if contacts.len()==0 and not blind{field("Address:",m("correspondence_address"))}
  }
  if mode=="title-sheet"{if not blind{correspondence-sheet()}else{title-only()};return}
  if mode=="supplement"{title-only();sec("supplementary",[Supplementary material]);return}
  front()
  {
    set par(first-line-indent:0pt)
    abstract-part()
  }
  s("body")
  s("figures")
  s("tables")
  if not blind{
    sec("acknowledgements",[Acknowledgements])
    sec("funding",[Funding])
  }
  for (k,label) in (("author-contributions",[Author contributions]),("competing-interests",[Competing interests]),("data-availability",[Data availability]),("ai-declaration",[AI declaration])){
    if has(safe(k)){heading(numbering:none,label);safe(k)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,above:14pt,below:7pt,sticky:true,strong([Appendix #numbering(h.numbering,..counter(heading).at(h.location())) #h.body]))
      s("appendix")
    }
  }
  refs-list()
  if has(s("supplementary")){sec("supplementary",[Supplementary material])}
  if mode=="complete" and not blind and (contacts.len()>0 or has(m("correspondence_address"))){pagebreak(weak:true);correspondence-sheet()}
}
