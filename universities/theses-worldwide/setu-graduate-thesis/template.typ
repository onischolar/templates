#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let selected=m("degree",d:"Ph.D.")
  let degree=if selected=="Ph.D."{"Doctor of Philosophy"}else if selected=="M.Phil."{"Master of Philosophy"}else if selected=="M.A."{"Master of Arts"}else if selected=="M.Sc."{"Master of Science"}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let lead=if m("spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  let vol=m("volume_number")
  let total=m("volume_total")
  let prefix=if has(vol) and has(total){str(vol)+"-"}else{""}
  let roman(..ns)=prefix+numbering("i",ns.pos().first())
  let arabic(..ns)=prefix+str(ns.pos().first())
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:25mm,bottom:30mm),numbering:none,footer-descent:19.2%)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:12pt,weight:"bold",upper(it.body))))
    heading(x)
  }
  align(center,{
    set text(size:15pt,weight:"bold")
    set par(leading:4pt,spacing:6pt,justify:false)
    v(.35fr)
    if has(m("title")){text(size:20pt,m("title"))}
    if has(m("subtitle")){parbreak();text(size:20pt,m("subtitle"))}
    if has(vol) and has(total){parbreak();[Volume #vol of #total]}
    v(.4fr)
    if names.len()>0{[#names.join(", ")#if has(m("qualifications")){[ #m("qualifications")]}]}
    v(.55fr)
    if has(degree){[Submitted in fulfilment of the Degree of #degree]}
    v(.3fr)
    if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"Authorised SETU institutional mark provided by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
      v(14pt)
    }
    parbreak();[South East Technological University]
    v(.65fr)
    if named and has(m("supervisors")){[Research Supervisors:];parbreak();m("supervisors")}
    v(.7fr)
    if has(m("submission_date")){[Submitted to SETU, #m("submission_date")]}
    v(.3fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:roman,number-align:center+bottom)
  if named and has(s("declaration")){
    fresh();front-title("Ethical Declaration");s("declaration")
    if has(s("signature")){
      parbreak()
      show image:set image(alt:"Candidate-provided signature image")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("signature")
    }else if has(m("signature_text")){parbreak();[Signed: #m("signature_text")]}
    if has(m("declaration_date")){parbreak();m("declaration_date")}
  }
  fresh();counter(figure.where(kind:image)).update(0)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named{front("Dedication",s("dedication"));front("Acknowledgements",s("acknowledgements"))}
  if has(s("abstract")){
    fresh();front-title("Abstract")
    set par(leading:0pt,spacing:6pt)
    align(center,{
      if has(m("title")){m("title")}
      if names.len()>0{parbreak();names.join(", ")}
    })
    parbreak();s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{front("Research Dissemination",s("publications"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh();front-title("Table of Contents",listed:false)
    set par(leading:0pt,spacing:0pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,name) in ((table,"List of Tables"),(image,"List of Figures")){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh();front-title(name)
      set par(leading:0pt,spacing:0pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front("List of Abbreviations",s("abbreviations"))
  front("Glossary of Terms",s("glossary"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    fresh();set page(numbering:arabic,number-align:center+bottom);counter(page).update(1)
    counter(heading).update(0)
    set par(spacing:lead+(lead+12pt))
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
    show heading:set block(sticky:true,above:lead+(lead+12pt),below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:12pt,weight:"bold",upper(it)))
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    let chapter-number(n)={let ch=counter(heading).get().at(0,default:0);if ch>0{[#ch.#n]}else{str(n)}}
    set figure(gap:6pt,numbering:chapter-number)
    set math.equation(numbering:n=>[(#chapter-number(n))])
    show figure:set par(spacing:6pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set text(size:10pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let reset()={counter(footnote).update(0);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
    let flow(c)={for x in seq(c){if major(x){fresh();reset()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,"References");render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh();counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:"Appendix")
      set figure(numbering:n=>[#numbering("A",counter(heading).get().at(0,default:1)).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().at(0,default:1)).#n)])
      let groups=()
      let current=()
      for x in seq(s("appendix")){
        if major(x) and current.any(major){groups.push(current);current=()}
        current.push(x)
      }
      if current.len()>0{groups.push(current)}
      for (i,group) in groups.enumerate(){
        fresh()
        {
          let letter=numbering("A",i+1)
          set page(numbering:(..ns)=>prefix+letter+"-"+str(ns.pos().first()),number-align:center+bottom)
          counter(page).update(1)
          reset()
          if not group.any(major){heading(level:1,"Supplementary Material")}
          for x in group{x}
        }
      }
    }
  }
}
