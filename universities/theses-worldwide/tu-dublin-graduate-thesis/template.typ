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
  let degree=if chosen=="phd"{tr("Doctor of Philosophy","Dochtúir Fealsúnachta")}else if chosen=="mphil"{tr("Master of Philosophy","Máistir Fealsúnachta")}else if chosen=="pgdip"{tr("Postgraduate Diploma by Research","Dioplóma Iarchéime trí Thaighde")}else if chosen=="dmus"{tr("Doctor of Music","Dochtúir Ceoil")}else if chosen=="dba"{tr("Doctor of Business Administration","Dochtúir Riaracháin Gnó")}else if chosen=="dcp"{tr("Doctor of Creative Practice","Dochtúir Cleachtais Chruthaithigh")}else{m("degree_title")}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:if ga{"ga"}else{"en"},region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:25mm,bottom:25mm),numbering:none,footer-descent:35%)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:12pt,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  align(center,{
    set par(leading:8pt,spacing:8pt)
    v(.6fr)
    if has(m("title")){text(size:20pt,m("title"))}
    if has(m("subtitle")){parbreak();text(size:20pt,m("subtitle"))}
    v(.7fr)
    if names.len()>0{[#names.join(", ")#if has(m("qualifications")){[, #m("qualifications")]}]}
    v(.65fr)
    tr("A thesis submitted for the award of","Tráchtas curtha isteach don dámhachtain")
    if has(degree){parbreak();degree}
    v(.6fr)
    tr("Technological University Dublin","Ollscoil Teicneolaíochta Bhaile Átha Cliath")
    if named and has(m("school")){parbreak();m("school")}
    v(.55fr)
    if named and has(m("supervisors")){[#tr("Supervisors:","Maoirseoirí:") #m("supervisors")]}
    v(.7fr)
    if has(m("submission_date")){m("submission_date")}
    v(.3fr)
  })
  fresh()
  let front(x,body)=if has(body){fresh();front-title(x,listed:false);body}
  if has(s("abstract")){front(tr("Abstract","Achoimre"),s("abstract"))}
  if named and has(s("declaration")){
    fresh();front-title(tr("Declaration","Dearbhú"),listed:false);s("declaration")
    if has(s("signature")){
      parbreak()
      show image:set image(alt:"Candidate-provided signature image")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("signature")
    }else if has(m("signatory")){parbreak();[#tr("Signature:","Síniú:") #m("signatory")]}
    if has(m("declaration_date")){parbreak();[#tr("Date:","Dáta:") #m("declaration_date")]}
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  if named{front(tr("Acknowledgements","Buíochas"),s("acknowledgements"))}
  front(tr("Abbreviations","Giorrúcháin"),s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or (named and has(s("publications"))){
    fresh();set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    context if query(heading.where(outlined:true)).len()>0{
      fresh();front-title(tr("Table of Contents","Clár na nÁbhar"),listed:false)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:heading.where(outlined:true),indent:1.5em)
    }
    context for (kind,label) in ((image,tr("List of Figures","Liosta Fíoracha")),(table,tr("List of Tables","Liosta Táblaí"))){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        fresh();front-title(label)
        set par(leading:3pt,spacing:3pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      }
    }
    fresh()
    counter(heading).update(0)
    set par(spacing:12pt+12pt*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:12pt+12pt,below:12pt)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:12pt,text(size:12pt,weight:"bold",upper(it)))
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure(supplement:tr("Table","Tábla"))
    show figure.where(kind:image):set figure(supplement:tr("Figure","Fíor"))
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh();counter(footnote).update(0)};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,tr("References","Tagairtí"));render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh();counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{tr("Appendix ","Aguisín ")+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:tr("Appendix","Aguisín"))
      flow(s("appendix"))
    }
    if named and has(s("publications")){fresh();heading(numbering:none,tr("List of Publications","Liosta Foilseachán"));s("publications")}
  }
}
