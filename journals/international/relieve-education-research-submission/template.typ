#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let es=meta.lang_code.starts-with("es")
  let tr(sp,en)=if es{sp}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong(it.body)
  show heading.where(level:5):it=>strong(emph(it.body))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,[#text(size:12pt,[#c.supplement#if n!=none{[ #n]}.]) #text(size:11pt,c.body)]))
  }
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(inset:4pt,align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:6pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()={
    let titles=if es{(meta.title,g("title_en"))}else{(g("title_es"),meta.title)}
    for v in titles.filter(has).dedup(){block(width:100%,below:6pt,sticky:true,align(center,strong(v)))}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block([#a.name#if a.at("corresponding",default:false){[ (#tr("Correspondencia","Corresponding author"))]}])
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) and not es{u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for v in units{block(v)}
      for k in ("department","location","address","email","orcid"){if has(a.at(k,default:"")){block(a.at(k))}}
    }
  }
  let abs(lang,k,t,kw,kw-title)={
    set par(first-line-indent:0pt)
    let a=if meta.lang_code.starts-with(lang){("abstract",k).filter(present).map(s).join(parbreak())}else{s(k)}
    if has(a){block(width:100%,sticky:true,align(center,strong(t)));a;parbreak()}
    let extra=if has(g(kw)){g(kw).replace("; ",",").replace(";",",").replace(", ",",").split(",").filter(has)}else{()}
    let words=if meta.lang_code.starts-with(lang){(meta.keywords_list+extra).dedup().join(", ")}else{extra.join(", ")}
    if has(words){block(width:100%,above:6pt,[#emph(kw-title): #words])}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{section(tr("Agradecimientos","Acknowledgements"),"acknowledgements");section(tr("Financiación","Funding"),"funding");section(tr("Contribuciones de autoría","Author contributions"),"author-contributions");section(tr("Datos biográficos","Author biographies"),"biography")}
    section(tr("Conflicto de intereses","Conflicts of interest"),safe("conflicts"))
    section(tr("Ética de la investigación","Research ethics"),safe("ethics"))
    section(tr("Disponibilidad de datos","Data availability"),safe("data-availability"))
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr("Referencias","References"))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if mode=="title"{title();identity();declarations()}
  else{
    title()
    if named{identity()}
    abs("es","abstract-es","Resumen","keywords_es","Palabras clave")
    abs("en","abstract-en","Abstract","keywords_en","Keywords")
    pagebreak(weak:true)
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    s("figures")
    s("tables")
    declarations()
    refs()
    if present("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..n)=>[#tr("Anexo","Appendix") #numbering("A.1",..n.pos())])
      show heading.where(level:1):it=>{pagebreak(weak:true);it}
      s("appendix")
    }
    section(tr("Material complementario","Supplementary material"),"supplement")
  }
}
