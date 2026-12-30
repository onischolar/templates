#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(en,fr,de,it)=if lang=="fr"{fr}else if lang=="de"{de}else if lang=="it"{it}else{en}
  let short=if has(g("running_title")){g("running_title")}else if has(meta.title) and meta.title.len()<=50{meta.title}else{""}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{let t=people.map(a=>a.name).join(" and ");if has(t) and t.len()<=60{t}else{""}}}else{""}
  let size=10pt
  let baseline=12pt
  let small=8pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:40mm,top:53.6mm,bottom:54.3mm),header-ascent:35%,header:context{
    let p=here().page()
    if p>1{
      set text(size:9pt)
      let odd=calc.odd(p)
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),if odd{[] }else{str(p)},smallcaps(if odd{short}else{shortnames}),if odd{str(p)}else{[]})
    }
  })
  set text(font:("Latin Modern Roman","New Computer Modern")+latin-serif,size:size,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:17pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  set enum(numbering:"(i)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show:oni-figures
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
  let details()=if named{
    for a in people{
      block(width:100%,above:5pt,below:5pt,{
        set text(size:small)
        set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
        smallcaps(a.name);parbreak()
        if units(a).len()>0{units(a).join("; ");parbreak()}
        for k in ("address","present_address","email","orcid","note"){if has(a.at(k,default:"")){if k=="present_address"{[Present address: ]};a.at(k);parbreak()}}
      })
    }
    if has(s("author-details")){s("author-details")}
  }
  let title()={
    set par(justify:false,first-line-indent:0pt)
    line(length:100%,stroke:.4pt)
    if has(meta.title){block(width:100%,above:22pt,below:18pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(meta.title))))}
    if named and people.len()>0{
      block(width:100%,below:12pt,align(center,text(size:11pt,[#emph(tr("by","par","von","di")) #smallcaps(people.map(a=>a.name).join(", ",last:tr(" and "," et "," und "," e ")))])))
    }
  }
  let abstract()={
    let native=s("abstract")
    let fr=s("abstract-fr")
    let en=s("abstract-en")
    align(center,line(length:30%,stroke:.4pt))
    let ab(label,tt,first,extra)=if has(tt) or has(first) or has(extra){
      block(width:100%,inset:(x:1cm),above:8pt,below:6pt,{
        set text(size:small)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        strong(emph(label))
        if has(tt){[ (#emph(tt))]}
        if has(first) or has(extra){[ — ]}
        if has(first){first}
        if has(extra){if has(first){parbreak()};extra}
      })
    }
    if lang=="fr"{
      ab("Résumé",none,native,fr)
      ab("Abstract",g("title_en"),en,none)
      if has(g("title_fr")) and g("title_fr")!=meta.title{ab("Titre",g("title_fr"),none,none)}
    }else if lang=="en"{
      ab("Abstract",none,native,en)
      ab("Résumé",g("title_fr"),fr,none)
      if has(g("title_en")) and g("title_en")!=meta.title{ab("Title",g("title_en"),none,none)}
    }else{
      ab(if lang=="de"{"Zusammenfassung"}else{"Riassunto"},none,native,none)
      ab("Résumé",g("title_fr"),fr,none)
      ab("Abstract",g("title_en"),en,none)
    }
    if has(g("msc")) or meta.keywords_list.len()>0 or has(g("keywords_fr")) or has(g("keywords_en")){
      block(width:100%,inset:(x:1cm),above:4pt,below:10pt,{
        set text(size:small)
        if has(g("msc")){[*#tr("Mathematics Subject Classification","Classification mathématique par sujets","Mathematische Klassifikation","Classificazione matematica")* — #g("msc")];parbreak()}
        if meta.keywords_list.len()>0{[*#tr("Key words and phrases","Mots clefs","Schlüsselwörter","Parole chiave")* — #meta.keywords_list.join(", ")];parbreak()}
        if has(g("keywords_fr")){[*Mots clefs* — #g("keywords_fr")];parbreak()}
        if has(g("keywords_en")){[*Key words and phrases* — #g("keywords_en")]}
      })
    }
  }
  let section(label,v)=if has(v){block(width:100%,above:baseline,below:baseline/2,[#strong(label) #v]);parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr("References","Références","Literatur","Bibliografia"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:small,leading:3.9pt,entry-spacing:1pt,hanging-indent:29pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))],number-align:left)
    show figure.where(kind:"theorem"):set figure(numbering:num)
    show figure.where(kind:"lemma"):set figure(numbering:num)
    show figure.where(kind:"proposition"):set figure(numbering:num)
    show figure.where(kind:"corollary"):set figure(numbering:num)
    show figure.where(kind:"definition"):set figure(numbering:num)
    show figure.where(kind:"algorithm"):set figure(numbering:num)
    set figure(numbering:num) if appendix
    oni-run-in-headings(run.join(),levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        counter(math.equation).update(0)
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let supplement()={
    heading(numbering:none,tr("Supplementary material","Matériel supplémentaire","Zusatzmaterial","Materiale supplementare"))
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  title()
  abstract()
  if has(s("body")){body(s("body"))}
  s("figures")
  s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,above:baseline,below:baseline/2,sticky:true,align(center,strong([#tr("Appendix","Appendice","Anhang","Appendice") #numbering("A",counter(heading).at(h.location()).first()). #h.body])))}
    let ap=s("appendix")
    body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
  }
  heading(numbering:none,tr("Statement on the use of artificial intelligence","Déclaration sur l’utilisation de l’intelligence artificielle","Erklärung zur Nutzung künstlicher Intelligenz","Dichiarazione sull’uso dell’intelligenza artificiale"))
  let ai=s(if named{"ai-declaration"}else{"ai-declaration-blind"})
  if has(ai){ai}
  else if g("ai_use")=="none"{tr("No artificial intelligence was used in preparing this manuscript.","Aucune intelligence artificielle n’a été utilisée pour préparer ce manuscrit.","Bei der Erstellung dieses Manuskripts wurde keine künstliche Intelligenz verwendet.","Nessuna intelligenza artificiale è stata utilizzata per preparare questo manoscritto.")}
  section(tr([Funding.],[Financement.],[Förderung.],[Finanziamento.]),s(if named{"funding"}else{"funding-blind"}))
  if named{section(tr([Acknowledgements.],[Remerciements.],[Danksagung.],[Ringraziamenti.]),s("acknowledgements"))}
  bib()
  details()
  if has(s("supplementary")){pagebreak(weak:true);supplement()}
}
