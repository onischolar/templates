#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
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
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1.25cm,all:true),leading:1.65pt,spacing:13.65pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(c)=if has(c){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:14pt,weight:"bold",c)))}
  let titles()={
    title(meta.title)
    for k in (t("title_es","title_en"),t("title_en","title_es")){
      let v=g(k)
      if has(v) and v!=meta.title{title(v)}
    }
  }
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    titles()
    for a in people{
      block(width:100%,sticky:true,[#strong(a.name)#if has(a.at("present_address",default:"")){footnote([#t("Dirección actual","Present address"): #a.present_address])}])
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in ((t("Dirección","Address"),a.at("address",default:"")),(t("Correo electrónico","Email"),a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block(t([Autor de correspondencia],[Corresponding author]))}
    }
    sect(t("Dirección actual (detalles)","Present address details"),"present-address")
  }
  let abstract(code,primary)={
    let legacy=if primary{s("abstract")}else{none}
    let native=s("abstract-"+code)
    if has(legacy) or has(native){
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:4.5pt)
      block(width:100%,above:6pt,below:3pt,sticky:true,strong(if code=="es"{"Resumen"}else{"Abstract"}))
      if has(legacy){legacy;parbreak()}
      if has(native){native;parbreak()}
    }
    let key=g("keywords_"+code)
    let keys=if primary{meta.keywords_list}else{()}
    if has(key) or keys.len()>0{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:4.5pt)
      block(width:100%,above:3pt,below:3pt,[#strong(if code=="es"{"Palabras clave:"}else{"Keywords:"}) #if keys.len()>0{keys.join("; ")}#if has(key){if keys.len()>0{[; ]};key}])
    }
  }
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      sect(t("Agradecimientos","Acknowledgements"),"acknowledgements")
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
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:1.25cm)}else{s("bib_manual")}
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
  if mode=="supplement"{
    title(t("Material suplementario","Supplementary material"));title(meta.title)
    if available("supplement"){s("supplement")}else{s("body")}
    refs()
  }else{
    if named{ident();pagebreak(weak:true);counter(footnote).update(0)}
    titles()
    abstract(t("es","en"),true)
    abstract(t("en","es"),false)
    if available("body"){pagebreak(weak:true);s("body")}
    s("figures");s("tables")
    declarations()
    refs()
    appendices()
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect(t("Material suplementario","Supplementary material"),"supplement")}
      else{block(width:100%,above:6pt,text(style:"italic",t([El material suplementario se presenta en un archivo independiente.],[Supplementary material is submitted as a separate file.])))}
    }
  }
}
