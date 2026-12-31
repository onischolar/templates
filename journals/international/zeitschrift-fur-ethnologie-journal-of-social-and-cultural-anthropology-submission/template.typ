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
  let primary=if meta.lang_code.starts-with("de"){"de"}else{"en"}
  let es=primary=="es"
  let ca=primary=="ca"
  let de-labels=("Present address":"Aktuelle Anschrift","Present address details":"Aktuelle Anschrift","Contact details":"Kontaktdaten","Acknowledgments":"Danksagung","Funding":"Finanzierung","Author contributions (CRediT)":"Beiträge der Autorinnen und Autoren (CRediT)","AI declaration":"KI-Erklärung","Conflicts of interest":"Interessenkonflikte","Ethics statement":"Ethikerklärung","Data availability":"Datenverfügbarkeit","Informed consent":"Einwilligung","References":"Literatur","Appendix":"Anhang","Figure":"Abbildung","Table":"Tabelle","Notes":"Anmerkungen","Figure legends":"Abbildungslegenden","Table notes":"Tabellenhinweise","Map legends":"Kartenlegenden","Display captions":"Abbildungs-, Karten- und Tabellenlegenden","Permissions":"Genehmigungen","Table material supplied separately.":"Tabellenmaterial separat beigefügt.")
  let tr(en,sp,ct:none)=if primary=="de"{de-labels.at(number-text(en),default:en)}else{en}

  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:12pt)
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
  let title()=block(width:100%,below:3pt,sticky:true,align(left,text(size:12pt,weight:"bold",meta.title)))
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set text(size:12pt)
    set par(first-line-indent:0pt)
    for (i,a) in authors.enumerate(){
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has)
      let vals=(units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("note",default:"")).filter(has)
      let orcid=a.at("orcid",default:"")
      block([#vals.join("; ")#if has(orcid){[; #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)]}#if has(a.at("present_address",default:"")){[; #tr("Present address","Dirección actual"): #a.present_address]}])
    }
    parbreak()
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Present address details","Dirección actual"),"present-address")
  }
  let front()={if available("abstract"){block([#strong(if primary=="de"{"Zusammenfassung"}else{"Abstract"}): #s("abstract")])};if meta.keywords_list.len()>0{block([#strong(if primary=="de"{"Schlüsselwörter"}else{"Keywords"}): #meta.keywords_list.join(", ")])}}
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements");sect(tr("Permissions","Permisos"),"permissions")}
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)",ct:"Contribució de les persones autores (CRediT)"),"author-contributions")}
    if named{sect(tr("Funding","Financiación"),"funding")}
    sect(tr("AI declaration","Declaración de uso de IA",ct:"Declaració d’ús d’IA"),safe("ai-declaration"))
    sect(tr("Conflicts of interest","Conflictos de intereses",ct:"Conflictes d’interès"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética",ct:"Declaració ètica"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos",ct:"Disponibilitat de dades"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:0.5cm,leading:1pt,spacing:1pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5cm)}else{s("bib_manual")}
  }
  let main()={
    s("body");sect(tr("Informed consent","Consentimiento informado"),safe("consent"))
    s("figures");s("tables")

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
      if hide-only{block(above:12pt,below:12pt,align(center,[\[#f.supplement #if n!=none{[#n]} #if primary=="de"{[hier]}else{[here]}\]]))}
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<educar-art>]);if hide-only{block(tr("Table material supplied separately.",""))}}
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
    if mode=="figures"{s("figure-legends");s("map-legends")}else{s("table-legends")}
  }
  else{
    title();if named{ident()};front()
    if mode=="manuscript"{capture(main(),hide-only:true)}else{main()}
    declarations();sect(tr("Notes","Notas"),"notes");refs()
    if mode=="manuscript"{context{let rows=query(<educar-art>).map(m=>m.value);if rows.len()>0 or ("figure-legends","table-legends","map-legends").any(available){pagebreak(weak:true);heading(numbering:none,tr("Display captions",""));for r in rows{if r.n!=none or has(r.title){block([#strong(if r.kind==image{tr("Figure","")}else{tr("Table","")}) #if r.n!=none{[#r.n. ]}#r.title]);if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)}}}}}}
    sect(tr("Figure legends",""),"figure-legends");sect(tr("Table notes",""),"table-legends");sect(tr("Map legends",""),"map-legends")
  }
}
