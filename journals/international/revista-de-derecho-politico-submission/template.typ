#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let en=g("manuscript_language",d:"es")=="en"
  let lang=if en{"en"}else{"es"}
  let L(es,eng)=if en{eng}else{es}
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.",..n.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(outlined:false,bookmarked:false)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let sec(k,h)=if has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()={
    block(width:100%,above:0pt,below:10pt,align(center,strong(meta.title)))
    let t=g(if en{"title_es"}else{"title_en"});if has(t){block(width:100%,below:8pt,align(center,strong(t)))}
  }
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if en and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let contacts()={
    for a in au{
      block([#strong(a.name)#if aff(a).len()>0{[: #aff(a).join("; ")]}])
      for k in ("department","location","address","email","phone","orcid","present_address","note"){let v=a.at(k,default:"");if has(v){block([#v])}}
    }
    s("author-note")
  }
  let identity()=if named and au.len()>0{
    block(width:100%,below:8pt,align(center,[#au.map(a=>a.name).join(", ")#footnote(contacts())]))
    for a in au{let u=aff(a);if u.len()>0{align(center,u.join("; "))}}
    if has(s("academic-status")){block(width:100%,align(center,s("academic-status")))}
  }
  let bi(k,name)={
    let raw=s("abstract-"+k)
    if has(raw) or (k==lang and has(s("abstract"))){
      heading(numbering:none,outlined:false,name)
      if k==lang and has(s("abstract")){s("abstract");parbreak()}
      if has(raw){raw;parbreak()}
    }
    let words=g("keywords_"+k)
    if has(words) or (k==lang and meta.keywords_list.len()>0){block([#strong(if k=="es"{"Palabras clave:"}else{"Keywords:"}) #if k==lang and meta.keywords_list.len()>0{meta.keywords_list.join("; ")}#if has(words){if k==lang and meta.keywords_list.len()>0{[; ]};words}])}
  }
  let toc()={
    for (k,h) in (("es","Sumario"),("en","Contents")){
      let v=s("contents-"+k)
      if has(v){heading(numbering:none,outlined:false,h);v;parbreak()}
      else if k==lang{heading(numbering:none,outlined:false,h);outline(title:none,depth:3,indent:auto)}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,L("Referencias bibliográficas","References"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let admin()={
    title()
    if named{contacts();sec("academic-status",L("Situación académica","Academic position"));sec("administrative-details",L("Datos administrativos","Administrative details"))}
    if has(g("word_count")){block([#L("Número de palabras:","Word count:") #g("word_count")])}
  }
  if mode=="administrative"{admin();return}
  title();identity();toc();bi("es","Resumen");bi("en","Abstract")
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",L("Agradecimientos","Acknowledgements"));sec("funding",L("Financiación","Funding"));sec("conflicts",L("Conflicto de intereses","Conflict of interest"))}
  sec(if named{"research-sex-data"}else{"research-sex-data-blind"},L("Datos de la investigación desglosados por sexo","Sex-disaggregated research data"))
  sec(if named{"ai-use"}else{"ai-use-blind"},L("Uso de IA","AI use"))
  if has(s("appendix")){heading(numbering:none,L("Apéndice","Appendix"));{set heading(numbering:none);s("appendix")}}
  refs()
  if mode=="complete"{pagebreak(weak:true);admin()}
  else if named and has(s("administrative-details")){block(L("Los datos administrativos figuran en una hoja independiente.","Administrative details are supplied separately."))}
}
