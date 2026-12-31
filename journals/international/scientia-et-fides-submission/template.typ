#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let primary=meta.lang_code.split("-").first()
  let es=primary=="es"
  let ca=primary=="ca"
  let translated=("fr":("Abstract":"Résumé","Keywords":"Mots-clés","Author biography":"Notice biographique","Contribution":"Contribution","Use of AI":"Utilisation de l’IA","Funding":"Financement","Conflicts of interest":"Conflits d’intérêts","References":"Références","Acknowledgments":"Remerciements","Present address":"Adresse actuelle","Present address details":"Adresse actuelle","Contact details":"Coordonnées","Permissions":"Autorisations","Figure":"Figure","Table":"Tableau","Appendix":"Annexe","Supplementary material":"Documents supplémentaires","Supplementary material is supplied separately.":"Documents supplémentaires fournis séparément."),"pl":("Abstract":"Streszczenie","Keywords":"Słowa kluczowe","Author biography":"Nota o autorze","Contribution":"Wkład","Use of AI":"Użycie AI","Funding":"Finansowanie","Conflicts of interest":"Konflikt interesów","References":"Bibliografia","Acknowledgments":"Podziękowania","Figure":"Rysunek","Table":"Tabela","Appendix":"Aneks","Supplementary material":"Materiały uzupełniające","Supplementary material is supplied separately.":"Materiały uzupełniające dostarczono oddzielnie."),"it":("Abstract":"Riassunto","Keywords":"Parole chiave","Author biography":"Nota biografica","Contribution":"Contributo","Use of AI":"Uso dell’IA","Funding":"Finanziamento","Conflicts of interest":"Conflitti di interesse","References":"Bibliografia","Acknowledgments":"Ringraziamenti","Figure":"Figura","Table":"Tabella","Appendix":"Appendice","Supplementary material":"Materiale supplementare","Supplementary material is supplied separately.":"Materiale supplementare fornito separatamente."),"de":("Abstract":"Zusammenfassung","Keywords":"Schlüsselwörter","Author biography":"Biografische Angaben","Contribution":"Beitrag","Use of AI":"Nutzung von KI","Funding":"Finanzierung","Conflicts of interest":"Interessenkonflikte","References":"Literaturverzeichnis","Acknowledgments":"Danksagung","Figure":"Abbildung","Table":"Tabelle","Appendix":"Anhang","Supplementary material":"Ergänzungsmaterial","Supplementary material is supplied separately.":"Ergänzungsmaterial wird separat bereitgestellt."))
  let tr(en,sp,ct:none)=if es{sp}else{translated.at(primary,default:(:)).at(number-text(en),default:en)}

  let authors=if named{meta.authors}else{()}
  let lead=5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:false),justify:true)
  set heading(numbering:(..n)=>if n.pos().first()==0{""}else{numbering("1.1.",..n.pos())})
  show heading.where(level:1,body:[Introduction]).or(heading.where(level:1,body:[Conclusion]),heading.where(level:1,body:[Conclusions]),heading.where(level:1,body:[Introducción]),heading.where(level:1,body:[Conclusión]),heading.where(level:1,body:[Wprowadzenie]),heading.where(level:1,body:[Zakończenie]),heading.where(level:1,body:[Einleitung]),heading.where(level:1,body:[Schluss]),heading.where(level:1,body:[Introduzione]),heading.where(level:1,body:[Conclusione])):set heading(numbering:none)
  show heading:set text(font:("Calibri Light",)+latin-sans,size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"normal")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:20pt,below:14pt,sticky:true)
  show heading.where(level:1):set block(above:24pt,below:15pt)
  show heading.where(level:4):set heading(outlined:false,bookmarked:false)
  show heading.where(level:5).or(heading.where(level:6)):set heading(outlined:false,bookmarked:false)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],ct:[Taula]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],ct:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,text(size:10pt,[#c.supplement#if n!=none{[ #n. ]}#c.body])))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=block(width:100%,below:15pt,sticky:true,align(left,text(font:("Calibri Light",)+latin-sans,size:18pt,weight:"bold",meta.title)))
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:11pt,below:11pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if authors.len()>0{block(width:100%,above:30pt,below:3pt,text(size:12pt,weight:"bold",authors.enumerate().map(pair=>[#pair.last().name#super(str(pair.first()+1))]).join(", ")))}
    for (i,a) in authors.enumerate(){
      let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has)
      let vals=(units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("note",default:"")).filter(has)
      let orcid=a.at("orcid",default:"")
      block([#super(str(i+1)) #vals.join("; ")#if has(orcid){linebreak();[ORCID: #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)]}#if has(a.at("present_address",default:"")){linebreak();[#tr("Present address","Dirección actual"): #a.present_address]}])
    }
    parbreak()
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Present address details","Dirección actual"),"present-address");sect(tr("Author biography","Nota biográfica"),"author-biography")
  }
  let field(l,content)=if has(content){block(width:100%,above:12pt,below:12pt,{set text(size:10pt);set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true);[#strong(l). #content]})}
  let front()={
    let parts=if primary=="en"{("abstract","abstract-en")}else{("abstract",)}
    field(tr("Abstract","Resumen"),parts.filter(available).map(s).join([ ]))
    let words=if primary=="en"{(meta.keywords_list.join(", "),g("keywords_en")).filter(has).dedup().join(", ")}else{meta.keywords_list.join(", ")}
    field(tr("Keywords","Palabras clave"),words)
    if primary!="en"{field("Abstract",s("abstract-en"));field("Keywords",g("keywords_en"))}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    field(tr("Contribution","Contribución"),s(safe("contribution")))
    if named{field(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)"),s("author-contributions"))}
    field(tr("Use of AI","Uso de IA"),s(safe("ai-declaration")))
    if named{field(tr("Funding","Financiación"),s("funding"))}
    field(tr("Conflicts of interest","Conflictos de intereses"),s(safe("conflicts")))
    field(tr("Ethics statement","Declaración ética"),s(safe("ethics")))
    field(tr("Data availability","Disponibilidad de datos"),s(safe("data-availability")))
    field(tr("Informed consent","Consentimiento informado"),s(safe("consent")))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:0.5cm,leading:3pt,spacing:3pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let main()={
    s("body")
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras",ct:"Llegendes de figures"),"figure-legends")
    sect(tr("Table notes","Notas de tablas",ct:"Notes de taules"),"table-legends")
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo",ct:"Annex"));{set heading(numbering:none);s("appendix")}}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,hide-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(f.body).filter(has)
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<educar-art>])
      if hide-only{block(above:12pt,below:12pt,align(center,[#f.supplement #if n!=none{[#n: ]}#if p!=none{p.title;if p.note!=none{[. #p.note]}}else if f.caption!=none{f.caption.body}]))}
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<educar-art>]);if hide-only{block([Table material supplied separately.])}}
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):if hide-only{x=>x}else{none}
    set heading(outlined:hide-only,bookmarked:hide-only)
    set math.equation(alt:"Equation")
    show math.equation:e=>if hide-only{e}else{pdf.artifact([])}
    show image:if hide-only{x=>x}else{none}
    show footnote:f=>if hide-only{f}else{context{pdf.artifact([#metadata(f.location())<educar-source-note>])}}
    body
  }
  show footnote.entry:e=>context if not query(<educar-source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(kind)=context{
    for (i,x) in query(<educar-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if x.n!=none or has(x.title){block(width:100%,sticky:true,inset:(bottom:6pt),strong([#tr("Table","Tabla",ct:"Taula") #if x.n!=none{[ #x.n. ]}#x.title]))}
        x.body
      }else{
        set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:tr([Figure],[Figura],ct:[Figura]),alt:x.alt)
        oni-figure(x.body,kind:image,caption:x.title)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    let caption-gap=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{captions;caption-gap;p.body}else{p.body;caption-gap;captions}
    if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })}
  if mode in ("figures","tables"){
    title();capture({s("body");s("figures");s("tables");s("appendix")})
    artwork(if mode=="figures"{image}else{table})
    if mode=="figures"{s("figure-legends")}else{s("table-legends")}
  }
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
  else{
    title();if named{ident()};front();declarations();main();if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements");sect(tr("Permissions","Permisos"),"permissions")}
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado.",ct:"El material complementari es presenta per separat."))}
    }
    sect(tr("Notes","Notas",ct:"Notes"),"notes");refs()
  }
}
