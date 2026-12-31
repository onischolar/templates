#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let author-line=people.map(a=>a.name).filter(has).join(", ")
  let fonts=("Calibri",)+latin-sans
  let lang=meta.lang_code
  let l(en,fr,de,es)=if lang=="fr"{fr}else if lang=="de"{de}else if lang=="es"{es}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right,header:context{
    set text(font:fonts,size:11pt)
    let authors=if named{people.map(a=>a.name).filter(has).join(", ")}else{""}
    let y=g("publication_year")
    let vol=g("volume")
    let pages=g("page_range")
    [#if has(authors){authors;[ ]}#if has(y){[(#y). ]}#meta.title. #emph[Linguistica Antverpiensia, New Series: Themes in Translation Studies]#if has(vol){[, #vol]}#if has(pages){[, #pages]}.]
  })
  set text(font:fonts,size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,lang:lang)
  let lead=1.8pt
  let gap=12pt
  set par(first-line-indent:0pt,leading:lead,spacing:gap,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show quote.where(block:true):set text(size:11pt)
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(size:11pt,weight:"regular",style:"normal")
  show figure.caption:it=>context{block(width:100%,below:6pt,sticky:true,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])}
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:gap)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("cine-note").step()
    context{let n=counter("cine-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<cine-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,above:24pt,below:24pt,sticky:true,align(center,text(size:18pt,weight:"bold",meta.title)))}
  if named{
    set par(spacing:0pt)
    for a in people{
      block(width:100%,align(center,strong(a.name)))
      for v in a.at("affiliation_list",default:()){block(width:100%,align(center,if has(v.at("name_en",default:"")){v.name_en}else{v.name}))}
      for field in (a.at("email",default:""),a.at("orcid",default:"")){if has(field){block(width:100%,align(center,field))}}
    }
    v(24pt,weak:true)
  }
  section(l("Abstract","Résumé","Zusammenfassung","Resumen"),"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong(l("Keywords:","Mots-clés:","Schlüsselwörter:","Palabras clave:")) #meta.keywords_list.join(", ")])}
  v(12pt,weak:true)
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}

  context{
    let entries=query(selector(<cine-note>).before(here()))
    if entries.len()>0 or present("notes") or (named and (present("acknowledgements") or present("funding") or present("author-note"))){
      heading(numbering:none,l("Endnotes","Notes finales","Endnoten","Notas finales"))
      if named{if present("acknowledgements"){s("acknowledgements");parbreak()};if present("funding"){s("funding");parbreak()};if present("author-note"){s("author-note");parbreak()}}
      set text(size:11pt)
      for e in entries {block(width:100%,[#str(e.value.n) #e.value.body])}
      s("notes")
    }
  }
  if present("bibliography") or present("bib_manual") or has(g("translated_references")){
    heading(numbering:none,l("References","Références","Literaturverzeichnis","Referencias"))
    if has(g("translated_references")){block(g("translated_references"))}
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:12pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  section(l("Supplementary material","Matériel supplémentaire","Ergänzende Materialien","Material suplementario"),"supplement")
}
