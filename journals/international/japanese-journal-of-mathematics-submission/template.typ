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
  let mode=g("document_part",d:"manuscript")
  let labels=(fr:("Résumé","Classification mathématique 2020","Mots-clés","Remerciements","Contributions des auteurs","Disponibilité des données","Conflits d’intérêts","Méthodologie de l’IA","Références","Matériel supplémentaire"),de:("Zusammenfassung","Mathematics Subject Classification 2020","Schlüsselwörter","Danksagung","Autorenbeiträge","Datenverfügbarkeit","Interessenkonflikte","KI-Methodik","Literatur","Ergänzungsmaterial"),en:("Abstract","Mathematics Subject Classification 2020","Keywords","Acknowledgements","Author contributions","Data availability statement","Conflict of interest","AI methodology","References","Supplementary material")).at(meta.lang_code,default:("Abstract","Mathematics Subject Classification 2020","Keywords","Acknowledgements","Author contributions","Data availability statement","Conflict of interest","AI methodology","References","Supplementary material"))
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+center,header:context{
    if counter(page).get().first()==1 and has(g("short_title")){
      set text(size:10pt)
      pdf.artifact(align(right,g("short_title")))
    }
  })
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:1em,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show selector(figure.where(kind:"theorem")).or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")): f=>{
    show strong:h=>if number-text(h.body).starts-with(number-text(f.supplement)){smallcaps(h.body)}else{h}
    block(above:6pt,below:6pt,f)
  }
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set footnote(numbering:"1)")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  let front-note={

    if has(g("msc_primary")) or has(g("msc_secondary")){
      block([*2010 Mathematics Subject Classification:* #if has(g("msc_primary")){[Primary #g("msc_primary").]} #if has(g("msc_secondary")){[Secondary #g("msc_secondary").]}])
    }
    if meta.keywords_list.len()>0{block([#strong[Key Words and Phrases:] #meta.keywords_list.join(", ")])}


  }
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:14pt,strong(text(size:15pt,meta.title))))
  }
  title-block()
  if mode=="cover-letter"{
    if named{block(authors.map(a=>a.name).join(", "));head([Cover letter],s("cover-letter"))}
    return
  }
  if named{
    align(center,block(above:4pt,text(size:12pt,authors.map(a=>a.name).join(", ",last:" and "))))

  }
  {
    if has(s("abstract")){block(inset:(x:24pt),above:8pt,below:10pt,text(lang:"en",size:12pt,[#strong([Abstract.]) #s("abstract")]))}
    if has(front-note){footnote(numbering:n=>[],front-note);counter(footnote).update(0)}
    s("body")
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      s("appendix")
    }
    if named{
      head([#labels.at(3)],s("acknowledgements"))
      head([Funding],s("funding"))
      head([#labels.at(4)],s("author-contributions"))
    }
    head([#labels.at(5)],safe("data-availability"))
    head([#labels.at(6)],safe("competing-interests"))
    head([#labels.at(7)],s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[#labels.at(8)]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:3pt)}else{s("bib_manual")}
    }
    head([#labels.at(9)],s("supplementary"))
  }
  if named {
    for a in authors{
      block(above:5pt,text(size:11pt,[#a.name
        #if has(units(a)){[, #units(a).join("; ")]}
        #if a.at("corresponding",default:false){[ (corresponding author)]}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ]))
    }
    if has(g("proof_recipient")){block([Proofs to: #g("proof_recipient")])}
    s("author-note")
  }
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);head([Cover letter],s("cover-letter"))}else{block([The cover letter is supplied separately.])}
  }
}
