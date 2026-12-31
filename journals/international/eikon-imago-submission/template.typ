#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let chosen=g("manuscript_language",d:"auto")
  let primary=if chosen=="auto"{meta.lang_code.split("-").first()}else{chosen}
  let es=primary=="es"
  let ca=primary=="ca"
  let translations=(
    fr:("Present address":"Adresse actuelle","Contact details":"Coordonnées","Author note":"Note de l’auteur","Author contributions (CRediT)":"Contributions des auteurs (CRediT)","AI declaration":"Déclaration d’utilisation de l’IA","Conflicts of interest":"Conflits d’intérêts","Ethics statement":"Déclaration éthique","Data availability":"Disponibilité des données","Bibliographic references":"Bibliographie","Sources and bibliographical references":"Sources et références bibliographiques","Informed consent":"Consentement éclairé","AI use in methods":"Utilisation de l’IA dans les méthodes","Methodological disclosures":"Déclarations méthodologiques","Figure legends":"Légendes des figures","Table notes":"Notes des tableaux","Appendix":"Annexe","Figure":"Figure","Table":"Tableau","Supplementary material":"Matériel complémentaire","Supplementary material is supplied separately.":"Le matériel complémentaire est fourni séparément.","Notes":"Notes","Sources":"Sources","Permissions":"Autorisations"),
    pt:("Present address":"Endereço atual","Contact details":"Dados de contacto","Author note":"Nota de autoria","Author contributions (CRediT)":"Contribuições dos autores (CRediT)","AI declaration":"Declaração de uso de IA","Conflicts of interest":"Conflitos de interesse","Ethics statement":"Declaração de ética","Data availability":"Disponibilidade de dados","Bibliographic references":"Bibliografia","Sources and bibliographical references":"Fontes e referências bibliográficas","Informed consent":"Consentimento informado","AI use in methods":"Uso de IA nos métodos","Methodological disclosures":"Declarações metodológicas","Figure legends":"Legendas das figuras","Table notes":"Notas das tabelas","Appendix":"Apêndice","Figure":"Figura","Table":"Tabela","Supplementary material":"Material suplementar","Supplementary material is supplied separately.":"O material suplementar é fornecido separadamente.","Notes":"Notas","Sources":"Fontes","Permissions":"Autorizações"),
    it:("Present address":"Indirizzo attuale","Contact details":"Recapiti","Author note":"Nota dell'autore","Author contributions (CRediT)":"Contributi degli autori (CRediT)","AI declaration":"Dichiarazione sull'uso dell'IA","Conflicts of interest":"Conflitti di interesse","Ethics statement":"Dichiarazione etica","Data availability":"Disponibilità dei dati","Bibliographic references":"Bibliografia","Sources and bibliographical references":"Fonti e riferimenti bibliografici","Informed consent":"Consenso informato","AI use in methods":"Uso dell'IA nei metodi","Methodological disclosures":"Dichiarazioni metodologiche","Figure legends":"Didascalie delle figure","Table notes":"Note delle tabelle","Appendix":"Appendice","Figure":"Figura","Table":"Tabella","Supplementary material":"Materiale supplementare","Supplementary material is supplied separately.":"Il materiale supplementare è fornito separatamente.","Notes":"Note","Sources":"Fonti","Permissions":"Autorizzazioni"),
    de:("Present address":"Aktuelle Anschrift","Contact details":"Kontaktdaten","Author note":"Anmerkung zur Autorenschaft","Author contributions (CRediT)":"Autorenbeiträge (CRediT)","AI declaration":"Erklärung zur KI-Nutzung","Conflicts of interest":"Interessenkonflikte","Ethics statement":"Ethikerklärung","Data availability":"Datenverfügbarkeit","Bibliographic references":"Literaturverzeichnis","Sources and bibliographical references":"Quellen und Literaturverzeichnis","Informed consent":"Einwilligung nach Aufklärung","AI use in methods":"Einsatz von KI in den Methoden","Methodological disclosures":"Methodische Erklärungen","Figure legends":"Abbildungslegenden","Table notes":"Tabellenanmerkungen","Appendix":"Anhang","Figure":"Abbildung","Table":"Tabelle","Supplementary material":"Ergänzungsmaterial","Supplementary material is supplied separately.":"Ergänzungsmaterial wird separat bereitgestellt.","Notes":"Anmerkungen","Sources":"Quellen","Permissions":"Genehmigungen")
  )
  let tr(en,sp,ct:none)=if es{sp}else if primary in ("fr","pt","it","de"){translations.at(primary).at(number-text(en),default:en)}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"normal")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:12pt)
  show heading.where(level:4):set heading(outlined:false,bookmarked:false)
  show heading.where(level:5):set heading(outlined:false,bookmarked:false)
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
  let title()=block(width:100%,below:3pt,sticky:true,align(left,text(size:12pt,weight:"bold",[#meta.title#if named and mode in ("manuscript","complete","title") and available("funding"){footnote(s("funding"))}])))
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:13.8pt,below:13.8pt)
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
    sect(tr("Author note","Nota de autoría"),"author-note");sect(tr("Artwork permissions","Permisos de reproducción"),"permissions")
  }
  let ab-label(lang,en,sp,ct)=if lang=="es"{sp}else if lang=="ca"{ct}else{en}
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=if primary==lang{("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    let current=primary==lang
    let structured=(("abstract-introduction",ab-label(lang,"Introduction","Introducción","Introducció")),("abstract-methods",ab-label(lang,"Method","Método","Mètode")),("abstract-results",ab-label(lang,"Results","Resultados","Resultats")),("abstract-discussion",ab-label(lang,"Discussion","Discusión","Discussió")),("abstract-conclusion",ab-label(lang,"Conclusions","Conclusiones","Conclusions")))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      block(width:100%,text(size:12pt,[#strong(label). #parts.join([ ])#if current{for (k,l) in structured{if available(k){[ *#l:* #s(k)]}}}]))
    }
    let words=(g(kw),if primary==lang{meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,above:6pt,text(size:12pt,[#strong(kw-label): #words.join("; ")]))}
  }
  let front()={
    let languages=(primary,if primary=="en"{"es"}else{"en"}).dedup()
    for lang in languages{
      if lang!=primary{
        let v=g("title_"+lang)
        if has(v){block(width:100%,above:6pt,text(size:12pt,weight:"bold",v))}
      }
      abstract-part(lang,"abstract-"+lang,if lang=="es"{"Resumen"}else if lang=="fr"{"Résumé"}else if lang=="pt"{"Resumo"}else if lang=="de"{"Zusammenfassung"}else if lang=="it"{"Riassunto"}else{"Abstract"},"keywords_"+lang,if lang=="es"{"Palabras clave"}else if lang=="fr"{"Mots-clés"}else if lang=="pt"{"Palavras-chave"}else if lang=="de"{"Schlüsselwörter"}else if lang=="it"{"Parole chiave"}else{"Keywords"})
    }


  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)",ct:"Contribució de les persones autores (CRediT)"),"author-contributions")}
    
    sect(tr("AI declaration","Declaración de uso de IA",ct:"Declaració d’ús d’IA"),safe("ai-declaration"))
    sect(tr("Conflicts of interest","Conflictos de intereses",ct:"Conflictes d’interès"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética",ct:"Declaració ètica"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos",ct:"Disponibilitat de dades"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:0.5cm,leading:1.5pt,spacing:1.5pt)
  let refs()=if available("bibliography") or available("bib_manual") or available("sources"){
    heading(tr("Sources and bibliographical references","Fuentes y referencias bibliográficas"))
    if available("sources"){heading(level:2,numbering:none,tr("Sources","Fuentes"));s("sources");parbreak()}
    heading(level:2,numbering:none,tr("Bibliographic references","Bibliografía"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5cm)}else if available("bib_manual"){s("bib_manual")}
  }
  let flow(body)=if has(body){
    let consent=s(safe("consent"))
    let ai=s(safe("ai-methods"))
    if not has(consent) and not has(ai){body}
    else{
      let parts=body.at("children",default:(body,))
      let i=parts.position(x=>x.func()==heading and ("method","métod","mètod").any(v=>lower(number-text(x.body)).contains(v)))
      let details={if has(consent){block([#tr("Informed consent","Consentimiento informado",ct:"Consentiment informat"): #consent])};if has(ai){block([#tr("AI use in methods","Uso de IA en métodos",ct:"Ús d’IA en mètodes"): #ai])}}
      if i==none{body;heading(numbering:none,tr("Methodological disclosures","Declaraciones metodológicas",ct:"Declaracions metodològiques"));details}
      else{parts.slice(0,i+1).join();details;parts.slice(i+1).join()}
    }
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras",ct:"Llegendes de figures"),"figure-legends")
    sect(tr("Table notes","Notas de tablas",ct:"Notes de taules"),"table-legends")
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo",ct:"Annex"));set heading(numbering:none);s("appendix")}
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
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<educar-art>])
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
  if mode=="title"{title();if named{if has(g("title_es")) and not es{block(strong(g("title_es")))};if has(g("title_en")) and primary!="en"{block(strong(g("title_en")))};ident()}}
  else if mode in ("figures","tables"){
    title();capture({s("body");s("figures");s("tables");s("appendix")})
    artwork(if mode=="figures"{image}else{table})
    if mode=="figures"{s("figure-legends")}else{s("table-legends")}
  }
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement");refs()}
  else{
    title();if named{block(authors.map(a=>a.name).join("; "));block(authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).join("; ")).join("; "))};front();main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado.",ct:"El material complementari es presenta per separat."))}
    }
    sect(tr("Notes","Notas",ct:"Notes"),"notes");refs();if named and mode=="complete"{ident()}
  }
}
