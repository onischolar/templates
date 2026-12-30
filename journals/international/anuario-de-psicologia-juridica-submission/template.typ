#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show raw: set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(left:1.27cm),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code.split("-").first()=="es"
  let t(a,b)=if es{a}else{b}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if g("margin_width")=="5"{5cm}else{2.5cm},numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1.27cm,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:12pt)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(c)=if has(c){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",c)))}
  let titles()={
    title(meta.title)
    for k in (t("title_es","title_en"),t("title_en","title_es")){
      let v=g(k)
      if has(v) and v!=meta.title{title(v)}
    }
  }
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([#t("Dirección actual","Present address"): #a.present_address])}])
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in ((t("Correo electrónico","Email"),a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block(t([Autor de correspondencia],[Corresponding author]))}
    }
    sect(t("Dirección actual (detalles)","Present address details"),"present-address")
    let correspondents=people.filter(a=>a.at("corresponding",default:false) and has(a.at("address",default:"")))
    if correspondents.len()>0 or available("contact-details"){
      heading(numbering:none,t([Correspondencia],[Correspondence]))
      for a in correspondents{block([#a.name: #a.address])}
      if available("contact-details"){s("contact-details");parbreak()}
    }
    sect(t("Agradecimientos","Acknowledgments"),"acknowledgements")
  }
  let keys(code,primary)={
    let key=g("keywords_"+code)
    let keys=if primary{meta.keywords_list}else{()}
    if has(key) or keys.len()>0{
      block(width:100%,above:6pt,below:6pt,[#strong(if code=="es"{"Palabras clave:"}else{"Keywords:"}) #if keys.len()>0{keys.join("; ")}#if has(key){if keys.len()>0{[; ]};key}])
    }
  }
  let abstract(code,primary)={
    let legacy=if primary{s("abstract")}else{none}
    let native=s("abstract-"+code)
    if has(legacy) or has(native){
      set par(first-line-indent:0pt)
      block(width:100%,above:6pt,below:6pt,sticky:true,strong(if code=="es"{"Resumen"}else{"Abstract"}))
      if has(legacy){legacy;parbreak()}
      if has(native){native;parbreak()}
    }
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if n!=none{block(width:100%,align(center,if f.kind==table{t([Insertar Tabla #n aquí.],[Insert Table #n here.])}else{t([Insertar Figura #n aquí.],[Insert Figure #n here.])}))}
  }
  let art()=context{
    let items=query(<submission-art>).map(x=>x.value)
    if items.len()>0{block(t([Las tablas y figuras se incluyen a continuación.],[Tables and figures are supplied below.]))}
    for p in items.filter(x=>x.kind==table)+items.filter(x=>x.kind!=table){
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
      if p.title!=none{block(width:100%,sticky:true,emph(p.title))}
      if p.kind==table{p.body}else{align(center,p.body)}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none{p.footnotes}
    }
  }
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      sect(t("Financiación","Funding"),"funding")
    }
    let suffix=if named{""}else{"-blind"}
    for (a,b,k) in (("Aprobación ética","Ethics approval","ethics"),("Consentimiento","Consent","consent"),("Declaración de IA","AI declaration","ai-declaration")){sect(t(a,b),k+suffix)}
    if available("conflicts"+suffix){sect(t("Conflicto de intereses","Conflict of interest"),"conflicts"+suffix)}
    else if g("conflict_status")=="none"{heading(numbering:none,t("Conflicto de intereses","Conflict of interest"));t([Los autores declaran que no existe conflicto de intereses.],[The authors declare no conflicts of interest.]);parbreak()}
    sect(t("Material suplementario","Supplementary material"),"supplement-description")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,t("Referencias","References"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:t([Apéndice],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,align(center,strong([#t("Apéndice","Appendix") #letter#if has(h.body) and h.body not in ([Appendix],[Apéndice]){[. #h.body]}])))
        if cuts.len()==0{heading(t("Apéndice","Appendix"))}
        pieces.slice(start,stop).join()
      }
    }
  }
  let titlepage()={
    titles()
    if has(g("running_title")){block(width:100%,[#t("Título abreviado","Short title"): #g("running_title")])}
    ident()
    keys(t("es","en"),true)
    keys(t("en","es"),false)
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{
    title(t("Material suplementario","Supplementary material"));title(meta.title)
    if available("supplement"){s("supplement")}else{s("body")}
    refs()
  }else{
    titlepage()
    if available("abstract") or available("abstract-es") or available("abstract-en"){
      pagebreak(weak:true)
      abstract(t("es","en"),true)
      abstract(t("en","es"),false)
    }
    if available("body"){pagebreak(weak:true)}
    {
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:x=>pdf.artifact([#metadata((kind:table,n:none,supplement:t([Tabla],[Table]),body:x,title:none,translated:none,note:none,footnotes:none))<submission-art> #t([La tabla sin título aparece al final del manuscrito.],[The unnumbered table appears at the end of the manuscript.])])
      s("body");s("tables");s("figures")
    }
    declarations()
    if available("extended-summary"){
      if es or mode=="complete"{heading(numbering:none)[Extended summary];s("extended-summary")}
      else{block(width:100%,above:6pt,text(style:"italic",[The extended summary is not included in English-language submissions.]))}
    }
    refs()
    art()
    appendices()
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect(t("Material suplementario","Supplementary material"),"supplement")}
      else{block(width:100%,above:6pt,text(style:"italic",t([El material suplementario se presenta en un archivo independiente.],[Supplementary material is submitted as a separate file.])))}
    }
  }
}
