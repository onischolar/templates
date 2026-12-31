#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let filled(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let bookman=("Bookman Old Style",)+latin-serif
  let names=people.map(a=>a.name)
  let header-name=if named{if has(g("running_author")){g("running_author")}else if names.len()>1{names.first()+" et al."}else{names.at(0,default:"")}}else{""}
  let pub-info={
    let a=([ISSN 1576-4729],if has(g("publication_issue")){[n. #g("publication_issue")]},if has(g("publication_year")){g("publication_year")},"https://www.historiaconstitucional.com",if has(g("publication_pages")){[#tr("pp.","págs.") #g("publication_pages")]}).filter(has)
    a.join(", ")
  }
  set document(title:meta.title,author:names,keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:30mm,y:25mm),header-ascent:34%,footer-descent:14%,
    header:context if counter(page).get().first()>1 and has(header-name){pdf.artifact(align(center,text(font:("Times New Roman",)+latin-serif,size:12pt,header-name)))},
    footer:context pdf.artifact(if counter(page).get().first()==1{
      align(center,{set text(font:bookman,size:10pt,top-edge:1em,bottom-edge:0pt)
        set par(leading:2pt,spacing:2pt,justify:false)
        [Historia Constitucional];linebreak();pub-info
      })
    }else{align(center,text(font:("Arial",)+latin-sans,size:12pt,counter(page).display("1")))})
  )
  set text(font:bookman,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=2.4pt
  set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead+6pt,justify:true)
  let heading-label(..n)={
    let a=n.pos()
    if a.len()==1{numbering("I.",a.first())}else{a.map(str).join(".")+"."}
  }
  set heading(numbering:heading-label)
  show heading:h=>context{
    let n=if h.numbering==none{none}else{counter(heading).display(h.numbering)}
    let t=if h.level==1{upper(h.body)}else{h.body}
    block(width:100%,above:14.4pt,below:6pt,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,justify:true)
      text(size:12pt,weight:"bold",if n==none{t}else{[#n #t]})
    })
  }
  show footnote.entry:set text(font:bookman,size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:(amount:.5cm,all:true),leading:2pt,spacing:8pt,justify:true)
  set footnote.entry(gap:6pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr("Figure","Figura"))
  show figure.where(kind:table):set figure(supplement:tr("Table","Tabla"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,justify:false)
  show figure.caption:set text(size:12pt)
  show image.where(alt:none):set image(alt:tr("Description not supplied.","Descripción no proporcionada."))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:(x:4pt,y:3pt))
  set math.equation(numbering:"(1)")
  show:oni-figures
  let section(k,l)=if filled(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let title()=for v in (meta.title,g("title_original"),g("title_en")).filter(has).dedup(){
    block(width:100%,sticky:true,below:14.4pt,align(center,{set par(first-line-indent:0pt,leading:3.2pt,justify:false);text(size:16pt,weight:"bold",v)}))
  }
  let identity()=if named{
    for a in people{
      block(width:100%,align(center,{set par(first-line-indent:0pt,justify:false,leading:2.8pt);text(size:14pt,a.name)}))
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(width:100%,align(center,{set par(first-line-indent:0pt,justify:false);units.join("; ")}))}
      if has(a.at("email",default:"")){block(width:100%,align(center,{set par(first-line-indent:0pt,justify:false);a.email}))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
      if has(a.at("address",default:"")){block([#tr("Address","Dirección") (#a.name): #a.address])}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual") (#a.name): #a.present_address])}
      if has(a.at("note",default:"")){block([#a.name: #a.note])}
    }
    section("author-note",tr("Author notes","Notas de autoría"))
  }
  let sumario()=context{
    let hs=query(heading).filter(h=>h.numbering!=none)
    if hs.len()>0{
      let entries=hs.map(h=>{
        let n=numbering(h.numbering,..counter(heading).at(h.location()))
        [#n #if h.level==1{upper(h.body)}else{h.body}]
      })
      block(width:100%,above:14.4pt,below:14.4pt,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
        [#strong[#tr("SUMMARY","SUMARIO"):] #entries.join(".- ")]
      })
    }
  }
  let abs-part(parts,l)=if parts.filter(has).len()>0{block(width:100%,above:6pt,below:6pt,{
    set par(first-line-indent:0pt,leading:lead,justify:true)
    [#strong[#l:] #parts.filter(has).dedup().join(parbreak())]
  })}
  let abstracts()={
    let english=meta.lang_code.starts-with("en")
    let original=(if not english{s("abstract")}else{none},s("abstract-original"))
    let en=(if english{s("abstract")}else{none},s("abstract-en"))
    abs-part(original,tr("Summary","Resumen"))
    abs-part(en,"Abstract")
    let k1=(g("keywords_original"),if not english{meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    let k2=(g("keywords_en"),if english{meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    if k1.len()>0{block(width:100%,{set par(first-line-indent:0pt);[#strong[#tr("Keywords","Palabras clave"):] #k1.join(", ")]})}
    if k2.len()>0{block(width:100%,{set par(first-line-indent:0pt);[#strong[Key Words:] #k2.join(", ")]})}
  }
  let main-body()={
    show strong:c=>emph(c.body)
    s("body");s("tables");s("figures")
  }
  let appendix()=if filled("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:tr("Appendix","Apéndice"))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(sticky:true,text(weight:"bold",[#tr("Appendix","Apéndice") #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[ #tr("Additional material","Material adicional")]}
    c
  }
  title();identity();sumario();abstracts();main-body()
  if filled("notes"){block([#tr("Additional note","Nota adicional")#footnote(s("notes"))])}
  appendix()
  section("figure-legends",tr("Additional figure captions","Pies de figura adicionales"))
  section("table-legends",tr("Additional table notes","Notas de tabla adicionales"))
  if filled("supplementary"){heading(numbering:none,tr("Supplementary material","Material suplementario"));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");s("supplementary")}
  for (k,l) in (("data-availability",tr("Data availability","Disponibilidad de datos")),("ethics",tr("Ethical considerations","Consideraciones éticas")),("competing-interests",tr("Competing interests","Conflictos de intereses")),("ai-declaration",tr("AI disclosure","Declaración de uso de IA"))){section(if named{k}else{k+"-blind"},l)}
  if named{
    section("author-contributions",tr("Author contributions","Contribuciones de autoría"))
    section("acknowledgements",tr("Acknowledgements","Agradecimientos"))
    section("funding",tr("Funding","Financiación"))
  }
  if filled("bibliography") or filled("bib_manual"){
    heading(numbering:none,tr("Bibliography","Bibliografía"))
    if filled("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead+6pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  block(width:100%,above:28.8pt,{
    set par(first-line-indent:0pt,justify:true)
    [Enviado el (Submission Date): #g("submission_date")]
    linebreak()
    [Aceptado el (Acceptance Date):]
  })
}
