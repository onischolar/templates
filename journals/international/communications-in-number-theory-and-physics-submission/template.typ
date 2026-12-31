#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let cjm=g("journal_layout",d:"cntp")=="cjm"
  let labels=(fr:("Résumé","Classification mathématique 2020","Mots-clés","Remerciements","Contributions des auteurs","Disponibilité des données","Conflits d’intérêts","Méthodologie de l’IA","Références","Matériel supplémentaire"),de:("Zusammenfassung","Mathematics Subject Classification 2020","Schlüsselwörter","Danksagung","Autorenbeiträge","Datenverfügbarkeit","Interessenkonflikte","KI-Methodik","Literatur","Ergänzungsmaterial"),en:("Abstract","Mathematics Subject Classification 2020","Keywords","Acknowledgements","Author contributions","Data availability statement","Conflict of interest","AI methodology","References","Supplementary material")).at(meta.lang_code,default:("Abstract","Mathematics Subject Classification 2020","Keywords","Acknowledgements","Author contributions","Data availability statement","Conflict of interest","AI methodology","References","Supplementary material"))
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:126pt,right:127.5pt,top:126pt,bottom:130pt),numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.rem(n,2)==1{if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      let fit=r.clusters()
      pdf.artifact(align(center,text(size:8pt,if fit.len()>90{fit.slice(0,90).join("")+"…"}else{r})))
    }
  })
  set page(numbering:none,header-ascent:15pt,footer-descent:21pt,header:context{
    let n=counter(page).get().first()
    if n==1{pdf.artifact(text(size:8pt,smallcaps[Cambridge Journal of Mathematics]))}
    else{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      let fit=r.clusters()
      let short=if fit.len()>90{fit.slice(0,90).join("")+"…"}else{r}
      pdf.artifact(grid(columns:(1fr,5fr,1fr),align:(left,center,right),text(size:11pt,if calc.even(n){str(n)}else{""}),text(size:11pt,short),text(size:11pt,if calc.odd(n){str(n)}else{""})))
    }
  },footer:context{
    if counter(page).get().first()==1{pdf.artifact(align(center,text(size:11pt,"1")))}
  }) if cjm
  set text(font:("Latin Modern Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.5pt,spacing:2.5pt,first-line-indent:18pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set math.equation(number-align:left) if cjm
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption.where(kind:table):set align(left) if cjm
  show figure.caption:set text(size:11pt)
  set table(inset:3pt)
  show table:set text(size:10pt) if cjm
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  let front-note={
    if has(g("msc_primary")) or has(g("msc_secondary")){
      if cjm{block([#smallcaps[MSC 2020 subject classifications:] #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[#if has(g("msc_primary")){[; ]}secondary #g("msc_secondary")]}.])}
      else{block([#strong([#labels.at(1):]) #g("msc_primary") #g("msc_secondary")])}
    }
  }
  let fund=if named{s("funding")}else{none}
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  if cjm{
    v(25pt)
    align(center,block(above:0pt,below:14pt,text(size:17.2pt,[#meta.title#if has(fund){footnote(numbering:n=>"*",fund)}])))
  }else{align(center,block(above:0pt,below:14pt,strong(text(size:17pt,[#meta.title#if has(fund){footnote(numbering:n=>"*",fund)}]))))}
  if has(fund){counter(footnote).update(0)}
  if named{
    align(center,block(above:4pt,text(size:11pt,smallcaps(authors.map(a=>a.name).join(", ",last:" and ")))))
    if has(g("dedication")){align(center,emph(g("dedication")))}
  }
  {
    if has(s("abstract")){block(inset:(x:36pt),above:8pt,below:10pt,text(size:10pt,s("abstract")))}
    if has(front-note) or meta.keywords_list.len()>0{block(inset:(x:36pt),text(size:9pt,[
      #front-note
      #if meta.keywords_list.len()>0{[#if cjm{smallcaps[Keywords and phrases:]}else{strong([#labels.at(2):])} #meta.keywords_list.join(", ")]}
    ]))}
    slots.body
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      s("appendix")
    }
    if named{
      head([#labels.at(3)],s("acknowledgements"))
      head([#labels.at(4)],s("author-contributions"))
    }
    head([#labels.at(5)],safe("data-availability"))
    head([#labels.at(6)],safe("competing-interests"))
    head([#labels.at(7)],s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[#labels.at(8)]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
    head([#labels.at(9)],s("supplementary"))
  }
  if named {
    for a in authors{
      block(above:5pt,text(size:10pt,[#smallcaps(a.name)
        #if has(units(a)){[, #units(a).join("; ")]}
        #if a.at("corresponding",default:false){[ (corresponding author)]}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ]))
    }
    s("author-note")
  }
}
