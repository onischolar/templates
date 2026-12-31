#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let lang=meta.lang_code
  let l(en,fr,es)=if lang=="fr"{fr}else if lang=="es"{es}else{en}
  let named=not meta.is_blind and mode in ("manuscript","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:"1.1.1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  let missing-alt=l("Alternative description is required for this illustration.","Une description alternative est requise pour cette illustration.","Se requiere una descripción alternativa de esta ilustración.")
  let alt-label=l("Alt text:","Texte alternatif :","Texto alternativo:")
  show image:i=>{i;if not has(i.alt) or i.alt=="Description not supplied."{block(width:100%,above:3pt,[#strong(alt-label) #missing-alt])}}
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt)
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show:oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    if p.kind==image{
      let descriptions=actual-alt(p.body,p.title).filter(has).dedup()
      block([#text(weight:"bold",l("Alt text:","Texte alternatif :","Texto alternativo:")) #if descriptions.len()>0{descriptions.join("; ")}else{l("Alternative description is required for this illustration.","Une description alternative est requise pour cette illustration.","Se requiere una descripción alternativa de esta ilustración.")}])
    }
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if mode=="complete" and (present("bibliography") or present("bib_manual")){
      heading(numbering:none,l("Reference checking list","Liste de vérification des références","Lista de comprobación de referencias"))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}else{s("bib_manual")}
    }else if present("bib_manual"){heading(numbering:none,l("Author-supplied references","Références fournies par les auteurs","Referencias aportadas por los autores"));s("bib_manual")}
  }
  let author-detail=if named{[ #if present("author-note"){s("author-note")} #for a in people{if has(a.at("note",default:"")){parbreak();[#a.name: #a.note]}} ]}else{none}
  let author-detail-present=g("author_details_note",d:false) or (named and (present("author-note") or people.any(a=>has(a.at("note",default:"")))))
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#strong(a.name)#if a==people.first() and author-detail-present{if mode=="manuscript"{footnote([ ])}else{footnote(author-detail)}}])
      if units.len()>0{block(units.join("; "))}
      let contacts=("address","email","phone","fax","orcid","present_address").map(k=>a.at(k,default:"")).filter(has).dedup()
      if contacts.len()>0{block(contacts.join("; "))}
    }
    let a=people.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email])}
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong(l("Abstract","Résumé","Resumen")));s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#l("Keywords","Mots-clés","Palabras clave"): #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}

  let kind=g("journal_section",d:"articles")
  let article-type=if kind=="review"{[Review article]}else if kind=="short"{[Short contribution]}else{[Article]}
  let declarations()={
    if named and mode in ("complete","title"){for (a,k) in ((l("Acknowledgements","Remerciements","Agradecimientos"),"acknowledgements"),(l("Funding","Financement","Financiación"),"funding"),(l("Author contributions","Contributions des auteurs","Contribuciones de autoría"),"author-contributions")){section(a,k)}}
    for (a,k) in ((l("Competing interests","Conflits d’intérêts","Conflictos de intereses"),"conflicts"),(l("Ethics","Éthique","Ética"),"ethics"),(l("Data availability","Disponibilité des données","Disponibilidad de datos"),"data-availability"),(l("AI disclosure","Déclaration d’utilisation de l’IA","Declaración de uso de IA"),"ai-use")){section(a,if named{k}else{k+"-blind"})}
  }
  if mode=="supplement"{heading(numbering:none,l("Supplementary material","Matériel supplémentaire","Material suplementario"));s("supplement");s("supplementary");return}
  if mode=="manuscript" and not named and author-detail-present{block(width:100%,below:paragraph-gap,sticky:true,[#strong(meta.title)#footnote([ ])])}else{title()}
  block(article-type)
  if has(g("word_count")){block([#l("Word count","Nombre de mots hors notes","Recuento de palabras sin notas"): #g("word_count")])}
  identity()
  if named{section(l("Contact details","Coordonnées","Datos de contacto"),"contact-details")}
  if mode=="title"{abstract();declarations();return}
  abstract()
  s("body");s("figures");s("tables");appendix()
  declarations()
  if named and mode=="manuscript" and (present("acknowledgements") or present("funding") or present("author-contributions") or author-detail-present){block([Author details and acknowledgements are supplied with the title page.])}
  section(l("Additional notes","Notes supplémentaires","Notas adicionales"),"notes")
  section(l("Data references","Références de données","Referencias de datos"),"data-references")
  refs()
  section(l("Additional figure captions","Légendes supplémentaires des figures","Leyendas adicionales de figuras"),"figure-legends")
  section(l("Additional table notes","Notes supplémentaires des tableaux","Notas adicionales de tablas"),"table-legends")
  if mode=="complete"{section(l("Supplementary material","Matériel supplémentaire","Material suplementario"),"supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","El material suplementario se entrega por separado."))}
}
