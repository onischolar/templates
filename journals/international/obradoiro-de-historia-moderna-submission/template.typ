#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:1.5cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let filled(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:(amount:1cm,all:true),leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):set par(leading:7.25pt,first-line-indent:0pt,spacing:7.25pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr("Figure","Figura"))
  show figure.where(kind:table):set figure(supplement:tr("Table","Tabla"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:tr("Description not supplied.","Descripción no proporcionada."))
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,l)=if filled(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let titles()={
    for v in (meta.title,g("title_es"),g("title_en")).filter(has).dedup(){block(width:100%,sticky:true,align(center,{set par(justify:false,first-line-indent:0pt);strong(upper(v))}))}
  }
  let identity()=if named{
    for a in people{
      block(width:100%,align(center,{set par(justify:false,first-line-indent:0pt);emph(a.name)}))
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(width:100%,align(center,emph(units.join("; "))))}
      if has(a.at("email",default:"")){block(width:100%,align(center,text(style:"italic",a.email)))}
      if a.at("corresponding",default:false){block(width:100%,align(center,tr("Corresponding author","Autor de contacto")))}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual") (#a.name): #a.present_address])}
      if has(a.at("address",default:"")){block([#tr("Address","Dirección") (#a.name): #a.address])}
      if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
      if has(a.at("note",default:"")){block([#a.name: #a.note])}
    }
    sec("author-note",tr("Author notes","Notas de autoría"))
  }
  let abstract-part(lang,k,label,kw,kw-label)={
    let vals=(if meta.lang_code.starts-with(lang){s("abstract")}else{none},s(k)).filter(has).dedup()
    if vals.len()>0{heading(numbering:none,outlined:false,label);{set par(first-line-indent:0pt);vals.join(parbreak())}}
    let ks=(g(kw),if meta.lang_code.starts-with(lang){meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    if ks.len()>0{block([#kw-label: #ks.join(", ")])}
  }
  let abstracts()={abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave");abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")}
  let ai=(s(if named{"ai-methods"}else{"ai-methods-blind"}),s(if named{"ai-declaration"}else{"ai-declaration-blind"})).filter(has).dedup()
  let body()={
    let c=s("body")
    if c==none{return}
    let parts=c.at("children",default:(c,))
    let idx=parts.position(x=>x.func()==heading and (lower(number-text(x.body)).contains("métod") or lower(number-text(x.body)).contains("method")))
    if ai.len()>0 and idx!=none{
      parts.slice(0,idx+1).join()
      block([#strong[#tr("Use of AI","Uso de IA"):] #ai.join(parbreak())])
      parts.slice(idx+1).join()
    }else{
      c
      if ai.len()>0{heading(numbering:none,tr("Use of AI","Uso de IA"));ai.join(parbreak())}
    }
    s("figures");s("tables")
    if filled("charts"){
      counter(figure.where(kind:image)).update(0)
      show figure.where(kind:image):set figure(supplement:tr("Chart","Gráfico"))
      s("charts")
    }
  }
  show footnote.entry:e=>context if not query(<ohm-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ohm-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ohm-table-note>#super(mark)]
        }
      }
      body
    }
    context {
      let entries=query(<ohm-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>calc.max(0,n - entries.len()))}
    }
  }
  let table-layout(p)={
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{table-layout(p)}else{oni-figure-layout(p)}
  })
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
  titles();identity();abstracts();body()
  if filled("notes"){block([#tr("Additional note","Nota adicional")#footnote(s("notes"))])}
  appendix()
  sec("figure-legends",tr("Additional figure captions","Pies de figuras adicionales"))
  sec("table-legends",tr("Additional table notes","Notas de tablas adicionales"))
  if filled("supplementary"){heading(numbering:none,tr("Supplementary material","Material suplementario"));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplementary")}
  for (k,l) in (("data-availability",tr("Data availability","Disponibilidad de datos")),("ethics",tr("Ethical considerations","Consideraciones éticas")),("competing-interests",tr("Competing interests","Conflictos de intereses"))){sec(if named{k}else{k+"-blind"},l)}
  if named{
    sec("author-contributions",tr("Author contributions","Contribuciones de autoría"))
    sec("acknowledgements",tr("Acknowledgements","Agradecimientos"))
    sec("funding",tr("Funding","Financiación"))
  }
  if filled("bibliography") or filled("bib_manual"){
    heading(numbering:none,tr("References","Bibliografía"))
    if filled("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
}
