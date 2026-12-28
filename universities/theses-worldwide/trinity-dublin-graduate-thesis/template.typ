#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let ga=m("language",d:"en")=="ga"
  let tr(en,ir)=if ga{ir}else{en}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[#tr("Table","Tábla") #counter(figure.where(kind:table)).display() #tr("(continued)","(ar lean)")] ))
  })
  show: oni-figures
  let chosen=m("degree",d:"Ph.D.")
  let degree=if chosen=="Ph.D."{tr("Doctor of Philosophy","Dochtúir Fealsúnachta")}else if chosen=="M.Litt."{tr("Master in Letters","Máistir Litríochta")}else if chosen=="M.Sc."{tr("Master in Science","Máistir Eolaíochta")}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let size=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"1.5")=="2"{size*1.3}else{size*.725}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:size,lang:if ga{"ga"}else{"en"},region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  if m("document_part",d:"thesis")=="abstract"{
    set par(leading:0pt,spacing:6pt)
    align(center,{
      if has(m("title")){text(size:14pt,weight:"bold",m("title"))}
      if names.len()>0{parbreak();names.join(", ")}
    })
    if has(s("abstract")){parbreak();s("abstract")}else if has(s("summary")){parbreak();s("summary")}
  }else{
    align(center,{
      set par(leading:6pt,spacing:6pt)
      v(.35fr)
      if m("cover_logo",d:"no")=="yes" and has(s("cover-logo")){
        show image:set image(alt:"Authorised Trinity institutional mark supplied by candidate")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("cover-logo")
        v(14pt)
      }
      if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
      if has(m("subtitle")){parbreak();text(size:14pt,m("subtitle"))}
      v(.85fr)
      text(size:14pt,weight:"bold",tr("Trinity College Dublin","Coláiste na Tríonóide, Baile Átha Cliath"))
      parbreak()
      tr("The University of Dublin","Ollscoil Bhaile Átha Cliath")
      v(.7fr)
      tr("A thesis submitted for the degree of","Tráchtas curtha isteach don chéim")
      if has(degree){parbreak();strong(degree)}
      if named and has(m("school")){parbreak();m("school")}
      v(.55fr)
      if names.len()>0{tr("by","le");parbreak();strong(names.join(", "))}
      if named and has(m("supervisor")){parbreak();[#tr("Supervisor:","Maoirseoir:") #m("supervisor")]}
      v(.7fr)
      if has(m("approval_year")){[#m("approval_year")]}
      v(.3fr)
    })
    fresh()
    counter(figure.where(kind:image)).update(0)
    counter(page).update(1)
    set page(numbering:"i",number-align:center+bottom)
    let front(x,body)=if has(body){fresh();front-title(x);body}
    if named{front(tr("Declaration","Dearbhú"),s("declaration"))}
    if has(s("summary")){front(tr("Summary","Achoimre"),s("summary"))}
    else if has(s("abstract")){front(tr("Summary","Achoimre"),s("abstract"))}
    if named{front(tr("Acknowledgements","Buíochas"),s("acknowledgements"));front(tr("Dedication","Tiomnú"),s("dedication"))}
    context if query(heading.where(outlined:true)).len()>0{
      fresh()
      front-title(tr("Table of Contents","Clár na nÁbhar"),listed:false)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    }
    context for (kind,label) in ((table,tr("List of Tables","Liosta Táblaí")),(image,tr("List of Figures","Liosta Fíoracha"))){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        fresh();front-title(label)
        set par(leading:3pt,spacing:3pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      }
    }
    front(tr("List of Abbreviations","Liosta Giorrúcháin"),s("abbreviations"))
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
      fresh()
      set page(numbering:"1",number-align:center+bottom)
      counter(page).update(1)
      counter(heading).update(0)
      set par(spacing:lead+6pt)
      set heading(numbering:"1.1")
      show heading:set block(sticky:true,above:lead+12pt,below:lead)
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
      show heading.where(level:2):set text(size:size,weight:"bold")
      show heading.where(level:3):set text(size:size,weight:"bold",style:"italic")
      set figure(gap:6pt)
      show figure:set par(spacing:6pt)
      show figure.caption:set text(size:size)
      show figure.caption:set par(leading:3pt,justify:false)
      show figure.where(kind:table):set figure(supplement:tr("Table","Tábla"))
      show figure.where(kind:image):set figure(supplement:tr("Figure","Fíor"))
      show table.cell:set text(size:size)
      show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
      show footnote.entry:set text(size:size - 1pt)
      show footnote.entry:set par(leading:2pt,spacing:2pt)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
      let flow(c)={for x in seq(c){if major(x){fresh()};x}}
      if has(s("body")){flow(s("body"))}
      if has(s("bibliography")){fresh();heading(numbering:none,tr("References","Tagairtí"));render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      if has(s("appendix")){
        fresh()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{tr("Appendix ","Aguisín ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
        show heading.where(level:1):set heading(supplement:tr("Appendix","Aguisín"))
        flow(s("appendix"))
      }
    }
  }
}
