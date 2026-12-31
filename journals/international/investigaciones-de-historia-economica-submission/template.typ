#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let filled(k)=has(s(k))
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let full=part in ("final","complete")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr("Figure","Figura"))
  show figure.where(kind:table):set figure(supplement:tr("Table","Tabla"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:table):c=>context block(width:100%,sticky:true,align(left,[#c.supplement #c.counter.display(c.numbering) #linebreak() #c.body]))
  show figure.caption.where(kind:image):c=>context block(width:100%,align(left,[#c.supplement #c.counter.display(c.numbering). #c.body]))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show image.where(alt:none):set image(alt:tr("Description not supplied.","Descripción no proporcionada."))
  show:oni-figures
  let sec(k,l)=if filled(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let titles()={
    let st=(if es{meta.title}else{g("title_es")},if es{g("title_es")}else{""}).filter(has).dedup()
    let et=(if not es{meta.title}else{g("title_en")},if not es{g("title_en")}else{""}).filter(has).dedup()
    for v in st+et{block(width:100%,sticky:true,align(left,text(weight:"bold",v)))}
  }
  let ident()=if named{
    for a in people{
      block(a.name)
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,k) in ((tr("Department","Departamento"),"department"),(tr("Address","Dirección"),"address"),(tr("Telephone","Teléfono"),"phone"),(tr("Email","Correo electrónico"),"email"),("ORCID","orcid"),(tr("Present address","Dirección actual"),"present_address"),(tr("Author note","Nota de autoría"),"note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia"))}
    }
    if has(g("telephone")){block([#tr("Telephone","Teléfono"): #g("telephone")])}
    sec("contact-details",tr("Contact details","Datos de contacto"))
    sec("author-note",tr("Author notes","Notas de autoría"))
  }
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=(if meta.lang_code.starts-with(lang){s("abstract")}else{none},s(key)).filter(has).dedup()
    if parts.len()>0{heading(numbering:none,outlined:false,label);parts.join(parbreak())}
    let vals=(g(kw),if meta.lang_code.starts-with(lang){meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    if vals.len()>0{block(width:100%,[#kw-label: #vals.join(", ")])}
  }
  let abstracts()={
    abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave")
    abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")
    if has(g("jel_codes")){block([#tr("JEL classification","Clasificación JEL"): #g("jel_codes")])}
  }
  let supplement()=if filled("supplementary"){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    sec("supplementary",tr("Supplementary material","Material suplementario"))
  }
  let appendix()=if filled("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:tr("Appendix","Apéndice"))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(sticky:true,strong([#tr("Appendix","Apéndice") #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[ #tr("Additional material","Material adicional")]}
    c
  }
  let references()={
    sec("sources",tr("Sources consulted","Fuentes consultadas"))
    if filled("bibliography") or filled("bib_manual"){
      heading(numbering:none,tr("References","Bibliografía"))
      if filled("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  let final-declarations()=if named{
    sec("acknowledgements",tr("Acknowledgements","Agradecimientos"))
    sec("funding",tr("Funding","Financiación"))
  }
  let declarations()={
    for (k,l) in (("data-availability",tr("Data availability","Disponibilidad de datos")),("ethics",tr("Ethical considerations","Consideraciones éticas")),("competing-interests",tr("Competing interests","Conflictos de intereses"))){sec(if named{k}else{k+"-blind"},l)}
    if named{sec("author-contributions",tr("Author contributions","Contribuciones de autoría"))}
    sec(if named{"ai-declaration"}else{"ai-declaration-blind"},tr("Declaration on the Use of Generative AI in Manuscript Preparation","Declaración sobre el uso de IA generativa en la preparación del manuscrito"))
  }
  if part=="title"{titles();ident();return}
  titles()
  ident()
  if named and people.len()>0{pagebreak(weak:true)}
  abstracts()
  s("body");s("figures");s("tables")
  if filled("maps"){
    counter(figure.where(kind:image)).update(0)
    show figure.where(kind:image):set figure(supplement:tr("Map","Mapa"))
    s("maps")
  }
  if filled("notes"){block([#tr("Additional note","Nota adicional")#footnote(s("notes"))])}
  appendix()
  sec("figure-legends",tr("Additional figure captions","Pies de figuras adicionales"))
  sec("table-legends",tr("Additional table notes","Notas de tablas adicionales"))
  supplement()
  if full{final-declarations()}else if named and (filled("acknowledgements") or filled("funding")){
    block([#tr("Acknowledgements and funding information are retained in the accepted manuscript.","Los agradecimientos y la financiación se conservan en el manuscrito aceptado.")])
  }
  declarations()
  references()
}
