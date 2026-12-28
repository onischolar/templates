#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let ga=m("language",d:"en")=="ga"
  let tr(en,ir)=if ga{ir}else{en}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[#tr("Table","Tábla") #counter(figure.where(kind:table)).display() #tr("(continued)","(ar lean)")]))
  })
  show: oni-figures
  let chosen=m("degree",d:"phd")
  let degree=if chosen=="phd"{tr("Doctor of Philosophy","Dochtúir Fealsúnachta")}else if chosen=="mphil"{tr("Master of Philosophy","Máistir Fealsúnachta")}else if chosen=="ma"{tr("Master of Arts","Máistir Ealaíon")}else if chosen=="msc"{tr("Master of Science","Máistir Eolaíochta")}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let lead=if m("spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  let volume=m("volume_number")
  let total=m("volume_total")
  let prefix=if has(volume) and has(total){str(volume)+"-"}else{""}
  let roman(..ns)=prefix+numbering("i",ns.pos().first())
  let arabic(..ns)=prefix+str(ns.pos().first())
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:if ga{"ga"}else{"en"},region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(inside:40mm,outside:20mm,top:20mm,bottom:30mm),binding:left,numbering:none,footer-descent:19.2%)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true,centred:false)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(if centred{center}else{left},text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let abstract-page(force:false)={
    if force or has(s("abstract")){
      front-title(tr("Abstract","Achoimre"),centred:true)
      set par(leading:0pt,spacing:6pt)
      align(center,{
        if has(m("title")){strong(m("title"))}
        if names.len()>0{parbreak();strong(names.join(", "))}
      })
      if has(s("abstract")){parbreak();s("abstract")}
      if has(m("keywords")){parbreak();[*#tr("Keywords:","Eochairfhocail:")* #m("keywords")]}
    }
  }
  if m("document_part",d:"thesis")=="abstract"{abstract-page(force:true)}else{
    align(center,{
      set text(size:14pt)
      set par(leading:6pt,spacing:6pt,justify:false)
      v(.2fr)
      if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
        show image:set image(alt:"Authorised University of Limerick mark provided by candidate")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("cover-logo")
        v(.35fr)
      }
      if has(m("title")){text(size:24pt,weight:"bold",m("title"))}
      if has(m("subtitle")){parbreak();text(size:14pt,m("subtitle"))}
      if has(volume) and has(total){parbreak();[#tr("Volume","Imleabhar") #volume #tr("of","as") #total]}
      v(.55fr)
      if names.len()>0{text(size:16pt,weight:"bold",[#names.join(", ")#if has(m("qualifications")){[, #m("qualifications")]}])}
      v(.75fr)
      tr("A thesis submitted for the degree of","Tráchtas curtha isteach le haghaidh na céime")
      if has(degree){parbreak();degree}
      parbreak();tr("University of Limerick","Ollscoil Luimnigh")
      v(.75fr)
      if named and has(m("supervisors")){[#tr("Supervisors:","Maoirseoirí:") #m("supervisors")]}
      v(.8fr)
      if has(m("submission_date")){[#tr("Submitted to University of Limerick,","Curtha isteach chuig Ollscoil Luimnigh,") #m("submission_date")]}
    })
    fresh()
    counter(figure.where(kind:image)).update(0)
    set page(numbering:roman,number-align:center+bottom)
    if has(s("abstract")){fresh();abstract-page()}
    if named and has(s("declaration")){
      fresh();front-title(tr("Declaration","Dearbhú"));s("declaration")
      if has(s("signature")){
        parbreak()
        show image:set image(alt:"Candidate-provided signature image")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("signature")
      }else if has(m("signatory")){parbreak();m("signatory")}
      if has(m("declaration_date")){parbreak();m("declaration_date")}
    }
    fresh()
    counter(figure.where(kind:image)).update(0)
    let front(x,body)=if has(body){fresh();front-title(x);body}
    if named{front(tr("Acknowledgements","Buíochas"),s("acknowledgements"));front(tr("Dedication","Tiomnú"),s("dedication"))}
    context if query(heading.where(outlined:true)).len()>0{
      fresh();front-title(tr("Table of Contents","Clár na nÁbhar"),listed:false)
      set par(leading:0pt,spacing:0pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    }
    context for (kind,label) in ((table,tr("List of Tables","Liosta Táblaí")),(image,tr("List of Figures","Liosta Fíoracha"))){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        fresh();front-title(label)
        set par(leading:0pt,spacing:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      }
    }
    let app-label=tr("Appendix","Aguisín")
    let app-pattern=if m("appendix_numbering",d:"letters")=="arabic"{"1"}else{"A"}
    context if has(s("appendix")){
      let entries=query(heading.where(level:1,outlined:true).after(<ul-appendix-start>))
      if entries.len()>0{
        fresh();front-title(tr("List of Appendices","Liosta Aguisíní"))
        set par(leading:0pt,spacing:0pt)
        outline(title:none,target:heading.where(level:1,outlined:true).after(<ul-appendix-start>),indent:0pt)
      }
    }
    front(tr("List of Abbreviations","Liosta Giorrúcháin"),s("abbreviations"))
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
      fresh();set page(numbering:arabic,number-align:center+bottom)
      counter(page).update(1)
      counter(heading).update(0)
      set par(spacing:lead+12pt*.5)
      set heading(numbering:"1.1")
      show heading:set block(sticky:true,above:lead+12pt,below:lead)
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
      show heading.where(level:2):set text(size:12pt,weight:"bold")
      show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
      set figure(gap:6pt)
      show figure:set par(spacing:6pt)
      show figure.caption:set par(leading:3pt,justify:false)
      show figure.where(kind:table):set figure(supplement:tr("Table","Tábla"))
      show figure.where(kind:image):set figure(supplement:tr("Figure","Fíor"))
      show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
      show footnote.entry:set par(leading:0pt,spacing:0pt)
      show quote.where(block:true):set par(leading:0pt,spacing:0pt)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
      let flow(c)={for x in seq(c){if major(x){fresh()};x}}
      if has(s("body")){flow(s("body"))}
      if has(s("bibliography")){fresh();heading(numbering:none,tr("References","Tagairtí"));render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      if has(s("appendix")){
        fresh();counter(heading).update(0)
        [#metadata(none) <ul-appendix-start>]
        set heading(numbering:(..ns)=>if ns.pos().len()==1{app-label+" "+numbering(app-pattern,ns.pos().first())}else{numbering(app-pattern+".1",..ns.pos())})
        show heading.where(level:1):set heading(supplement:app-label)
        flow(s("appendix"))
      }
    }
  }
}
