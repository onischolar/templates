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
  let named = not meta.is_blind and mode in ("manuscript","review-copy","cover","title")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let lang=meta.lang_code.split("-").first()
  let tr(es,en)=if lang=="es"{es}else{en}
  let secondary=if lang=="es"{"en"}else{"es"}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if lang=="en" and has(u.at("name_en",default:"")){u.name_en}else if has(u.at("name",default:"")){u.name}else{u.at("name_en",default:"")}).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt, justify:false,leading:15.6pt)
  show heading: set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){block(width:100%,sticky:it.position==top,align(center,[#strong[#it.supplement #it.counter.display(it.numbering)]. #it.body]))}else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(top:.5pt,bottom:.5pt,left:none,right:none))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)

  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,text(size:14pt,weight:"bold",t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let titles()={
    first-title()
    if has(g("title_"+secondary)){first-title(t:g("title_"+secondary))}
  }
  let abstract()={
    for k in (lang,secondary){
      set text(lang:k)
      let abs=if k==lang{(s("abstract"),s("abstract-"+k)).filter(has).join(parbreak())}else{s("abstract-"+k)}
      let keys=if k==lang{meta.keywords_list.join(", ")}else if k=="en" and meta.keywords_en_list.len()>0{meta.keywords_en_list.join(", ")}else{g("keywords_"+k)}
      if has(abs){heading(numbering:none,if k=="es"{[Resumen]}else{[Abstract]});abs;parbreak()}
      if has(keys){block(width:100%,above:8pt)[#if k=="es"{[Palabras clave:]}else{[Keywords:]} #keys]}
    }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)

    if authors.len()>0 {
      let print-orcid=true
      for a in authors {
        block([#a.name#if a.at("corresponding",default:false){tr([ (Autor de correspondencia)],[ (Corresponding author)])}#if has(a.at("email",default:"")){[: #a.email]}])
        for u in affiliations(a){block(u)}
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("present_address",default:"")){block([#tr([Dirección actual:],[Present address:]) #a.present_address])}
        if has(a.at("note",default:"")){block(a.note)}
        if has(a.at("phone",default:"")){block([#tr([Teléfono:],[Telephone:]) #a.phone])}
        if has(a.at("fax",default:"")){block([Fax: #a.fax])}
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([#tr([Dirección postal:],[Correspondence address:]) #g("correspondence_address")])}
    if has(g("word_count")) { block([#tr([Número de palabras:],[Word count:]) #g("word_count")]) }
    if has(g("correspondence_fax")){block([#tr([Fax de correspondencia:],[Correspondence fax:]) #g("correspondence_fax")])}
    section(tr([Datos de contacto],[Contact details]),"contact-details")
    section(tr([Nota de autor],[Author note]),"author-note")
    section(tr([Dirección actual],[Present address details]),"present-address")
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none,tr([Declaración sobre el uso de IA],[AI use disclosure]))
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none,tr([Referencias],[References]))
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let paired(t,k,safe,fallback:none)={
    let value=if named and available(k){s(k)}else{s(safe)}
    if has(value) or has(fallback){heading(numbering:none,t);if has(value){value}else{fallback};parbreak()}
  }
  let declarations()={
    if named{section(tr([Agradecimientos],[Acknowledgements]),"acknowledgements");section(tr([Contribuciones de autoría],[Author contributions]),"author-contributions");section(tr([Biografía],[Author biography]),"author-biography")}
    paired(tr([Financiamiento],[Funding]),"funding","funding-blind",fallback:none)
    let conflicts=if named{("conflicts","competing-interests").map(s).filter(has).dedup()}else{("conflicts-blind","competing-interests-blind").map(s).filter(has).dedup()}
    if conflicts.len()>0{heading(numbering:none,tr([Conflicto de intereses],[Conflicts of interest]));conflicts.join(parbreak())}
    paired(tr([Aprobación ética],[Ethics approval]),"ethics","ethics-blind",fallback:none)
    paired(tr([Consentimiento informado],[Informed consent]),"consent-participate","consent-blind")
    paired(tr([Disponibilidad de datos],[Data availability]),"data-availability","data-availability-blind")
    if named{section(tr([Consentimiento para publicación],[Consent for publication]),"consent-publication");section(tr([Permisos],[Permissions]),"permissions")}
    ai-statement()
  }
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
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([#tr([Apéndice],[Appendix]) #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,tr([Apéndice],[Appendix]))}
        pieces.slice(start,end).join()
      }
    }
  }

  let suppl() = {
    first-title(t:tr([Material suplementario],[Supplementary material]))
    titles()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");s("supplementary")
    section(tr([Leyendas de archivos suplementarios],[Supplementary file captions]),"supplementary-caption")
  }

  show footnote.entry:e=>context{if mode!="figures" or not query(<eks-source-footnote>).any(m=>m.value==e.note.location()){e}}
  let capture(body,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<eks-art>])
      if not source-only{
        block(width:100%,above:8pt,below:8pt,align(center,[
          #tr([Figura],[Figure]) #n. #if p!=none and has(p.title){p.title}else if f.caption!=none{f.caption.body}
          #linebreak() #tr([La imagen se entrega por separado.],[Image supplied separately.])
          #if p!=none{if has(p.translated){p.translated};if has(p.note){p.note};p.footnotes}
        ]))
      }
    }
    if source-only{
      show text:none
      show table:none
      show figure.where(kind:table):none
      show heading:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<eks-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      pdf.artifact(body)
    }else{body}
  }
  let images()=context{
    let rows=query(<eks-art>).map(x=>x.value)
    for (i,r) in rows.enumerate(){
      if i>0{pagebreak(weak:true)}
      r.body
      block(width:100%,align(center,[#tr([Figura],[Figure]) #r.n. #r.title]))
      if has(r.translated){r.translated}
      if has(r.note){r.note}
      r.footnotes
    }
  }
  if mode=="title"{titles();if named{ident()}}
  else if mode=="cover"{first-title(t:tr([Carta de presentación],[Cover letter]));titles();if named{ident();s("cover-letter")}}
  else if mode=="figures"{capture({s("introduction");s("body");s("figures");s("tables");appendix()},source-only:true);images()}
  else if mode=="supplement"{suppl();if available("supplement") or available("supplementary") or available("supplementary-caption"){refs()}}
  else{
    if named {titles();ident();pagebreak(weak:true)}
    titles();abstract()
    let material={s("introduction");s("body");s("tables");s("figures")}
    if mode=="review-copy"{material}else{capture(material)}
    let conclusions=("conclusion","conclusions").map(s).filter(has)
    if conclusions.len()>0{heading(tr([Conclusiones],[Conclusions]));conclusions.join(parbreak())}
    section(tr([Leyendas adicionales],[Additional figure legends]),"figure-legends")
    section(tr([Fortalezas y limitaciones],[Strengths and limitations]),"limitations");section(tr([Abreviaturas],[Abbreviations]),"abbreviations")
    declarations();refs();if mode=="review-copy"{appendix()}else{capture(appendix())}
    if mode=="review-copy"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);suppl()}
      if named{section(tr([Carta de presentación],[Cover letter]),"cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){block(width:100%,above:6pt,tr([El material suplementario se entrega por separado.],[Supplementary material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,above:6pt,tr([La carta se entrega por separado.],[The cover letter is supplied separately.]))}
    }
  }
}
