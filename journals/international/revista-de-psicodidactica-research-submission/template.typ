#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let end-ack=false
  let es=meta.lang_code=="es"
  let tr(a,b)=if es{a}else{b}
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","biography","manuscript"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  let line-on=g("line_numbers",d:false) and mode in ("manuscript","review-copy")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if line-on
  show figure: set par.line(numbering:none) if line-on
  show table: set par.line(numbering:none) if line-on
  show raw: set par.line(numbering:none) if line-on
  show footnote.entry: set par.line(numbering:none) if line-on
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:11pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11pt)
  show heading.where(level:4):set text(weight:"regular",size:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let titles()={first-title();if has(g("translated_title")){first-title(t:g("translated_title"))}}
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    for language in (if es{("es","en")}else{("en","es")}){
      let primary=(language=="es")==es
      let label=if language=="es"{"Resumen"}else{"Abstract"}
      let kw=if language=="es"{"Palabras clave:"}else{"Keywords:"}
      let parts=if language=="es"{(("Objetivo","objective"),("Método","methods"),("Resultados","results"),("Conclusiones","conclusions"))}else{(("Objective","objective"),("Method","methods"),("Results","results"),("Conclusions","conclusions"))}
      let blocks=()
      for (l,k) in parts{
        let general=if primary{s("abstract-"+k)}else{none}
        let explicit=s("abstract-"+k+"-"+language)
        if has(general) or has(explicit){
          blocks.push([#strong[#l:] #if has(general){general}#if has(general) and has(explicit) and general!=explicit{[ ]}#if has(explicit) and explicit!=general{explicit}])
        }
      }
      let explicit=s("abstract-"+language)
      let general=if primary{s("abstract")}else{none}
      let words=if primary{meta.keywords_list.join("; ")}else{g("translated_keywords")}
      let registration=if named{g("trial_registration")}else{g("trial_registration_blind")}
      if blocks.len()>0 or has(general) or has(explicit) or has(words) or (primary and has(registration)){
        heading(numbering:none,label)
        {
          set text(lang:language)
          set par(first-line-indent:0pt)
          if blocks.len()>0{blocks.join([ ]);parbreak()}
          if has(general){general;parbreak()}
          if has(explicit) and explicit!=general{explicit;parbreak()}
          if has(words){block(width:100%,[#emph[#kw] #words])}
          if primary and has(registration){block([#emph[ #tr("Registro del ensayo clínico:","Trial registration:")] #registration])}
        }
      }
    }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)

    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([#tr("Dirección actual:","Present address:") #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let print-orcid=g("print_author_orcids",d:false)
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false) or (print-orcid and has(a.at("orcid",default:"")))) {
        block([#a.name#if a.at("corresponding",default:false){[ (#tr("Autor de correspondencia","Corresponding author"))]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([#tr("Dirección de correspondencia:","Correspondence address:") #g("correspondence_address")])}
    if has(g("word_count")) { block([#tr("Número de palabras:","Word count:") #g("word_count")]) }
    if has(g("short_title")) { block([#tr("Título abreviado:","Short title:") #g("short_title")]) }
    section(tr("Datos de contacto","Contact details"),"contact-details")
    section(tr("Nota de autoría","Author note"),"author-note")
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none,tr("Declaración sobre el uso de inteligencia artificial generativa","Declaration of generative AI and AI-assisted technologies in the manuscript preparation process"))
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none,tr("Referencias","References"))
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    if not end-ack {
      if mode in ("title","review-copy"){section(tr("Agradecimientos","Acknowledgments"),"acknowledgements")}else if available("acknowledgements"){block(width:100%,[ #tr("Los agradecimientos se incluyen en la portada separada.","Acknowledgments belong on the separate title page.")])}
    }
    section(tr("Declaración de contribución de autoría CRediT","CRediT authorship contribution statement"),"author-contributions")
    section(tr("Consideraciones éticas","Ethical considerations"),"ethics")
    section(tr("Consentimiento para participar","Consent to participate"),"consent-participate")
    section(tr("Consentimiento para publicación","Consent for publication"),"consent-publication")
    if mode in ("title","review-copy"){
      if available("conflicts"){section(tr("Conflicto de intereses","Declaration of competing interests"),"conflicts")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none,tr("Conflicto de intereses","Declaration of competing interests"));tr([Los autores declaran que no tienen conflictos de intereses.],[The authors declare no competing interests.])}
    }else if available("conflicts") or g("conflict_status",d:"unspecified")=="none"{block(width:100%,[ #tr("La declaración de conflictos de intereses se incluye en la portada separada.","The declaration of competing interests belongs on the separate title page.")])}
    section(tr("Financiación","Funding"),"funding")
    section(tr("Disponibilidad de datos","Data availability"),"data-availability")
    
  }


  set heading(numbering:none)

  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:tr([Apéndice],[Appendix]),numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([#tr("Apéndice","Appendix") #letter#if has(h.body) and h.body not in ([Appendix],[Apéndice]){[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,tr([Apéndice],[Appendix]))}
        pieces.slice(start,end).join()
      }
    }
  }

  let suppl() = {
    first-title(t:tr([Material suplementario],[Supplementary material]))
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    section(tr("Leyendas de archivos suplementarios","Supplementary file captions"),"supplementary-caption")
  }

  let capture(body)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artwork-export>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let figures-only(body)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      block(width:100%,breakable:true,{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        parbreak();block(width:100%,above:4pt,text(style:"italic",tr([La figura se adjunta como archivo gráfico independiente.],[Figure supplied as a separate artwork file.])))
      })
    }
    body
  }
  if mode=="title" {titles(); if named {ident();private()}}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section(tr("Leyendas de figuras adicionales","Additional figure captions"),"figure-legends")}
    capture({s("body");s("tables");s("figures");appendix()})
    artwork(legends:mode=="captions")
  }
  else if mode=="supplement" {suppl();if available("supplement") or available("appendix"){refs()}}
  else if mode=="highlights" {first-title(t:tr([Puntos destacados],[Highlights]));first-title();s("highlights")}
  else if mode=="cover"{first-title(t:tr([Carta de presentación],[Cover letter]));if named{ident();s("cover-letter")}}
  else {
    if available("abbreviations"){first-title(t:[#title#footnote(s("abbreviations"))]);if has(g("translated_title")){first-title(t:g("translated_title"))}}else{titles()}
    if named{ident()}
    abstract()
    let manuscript()={flow(s("body"));s("tables");s("figures");appendix()}
    if mode=="manuscript"{figures-only(manuscript())}else{manuscript()}
    section(tr("Leyendas de figuras adicionales","Additional figure captions"),"figure-legends")
    if not named or not available("data-availability"){section(tr("Disponibilidad de datos","Data availability"),"data-availability-blind")}
    if named{private()}else{section(tr("Consideraciones éticas","Ethical considerations"),"ethics-blind");section(tr("Consentimiento para participar","Consent to participate"),"consent-participate-blind");section(tr("Consentimiento para publicación","Consent for publication"),"consent-publication-blind")}
    ai-statement()
    refs()
    if mode=="review-copy" {if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);suppl()};section(tr("Puntos destacados","Highlights"),"highlights");if named{section(tr("Carta de presentación","Cover letter"),"cover-letter")}}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice(tr("El material suplementario se presenta por separado.","Supplementary material is submitted separately."))}
    if omitted-slot("highlights") {omission-notice(tr("Los puntos destacados se presentan por separado.","Highlights are submitted separately."))}
    if named and omitted-slot("cover-letter"){omission-notice(tr("La carta de presentación se presenta por separado.","The cover letter is submitted separately."))}
    if omitted-slot("supplementary-caption"){omission-notice(tr([Las leyendas se presentan con el material suplementario separado.],[Supplementary file captions are supplied with the separate supplement.]))}
  }
}
