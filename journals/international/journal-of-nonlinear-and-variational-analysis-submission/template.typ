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
  set page(paper:"us-letter",margin:(left:1in,right:86.5pt,top:1in,bottom:68pt),numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.rem(n,2)==1{if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      let fit=r.clusters()
      pdf.artifact(align(center,text(size:8pt,if fit.len()>90{fit.slice(0,90).join("")+"…"}else{r})))
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.1pt,spacing:3.1pt,first-line-indent:18pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>align(center,if it.numbering==none{it}else{upper(it)})
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first()),n))
  show heading.where(level:1):h=>{if h.numbering!=none{counter(math.equation).update(0)};h}
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      let sec=calc.max(1,counter(heading).at(e.location()).first())
      let pat=if query(selector(<jnva-appendix>).before(e.location())).len()>0{"(A.1)"}else{"(1.1)"}
      link(r.target,[Equation #numbering(pat,sec,counter(math.equation).at(e.location()).first())])
    }else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  align(center,block(above:25pt,below:12pt,strong(text(size:12pt,upper(meta.title)))))
  if mode=="cover-letter"{
    if named {
      block(authors.map(a=>a.name).join(", "))
      head([Cover letter],s("cover-letter"))
      head([Academic highlights],s("academic-highlights"))
      head([Suggested reviewers],s("reviewer-suggestions"))
    }
    return
  }
  if named and authors.len()>0{
    align(center,block(text(size:10pt,authors.enumerate().map(((i,a))=>[#smallcaps(a.name)#super(str(i+1)+if a.at("corresponding",default:false){"*"}else{""})]).join(", "))))
    align(center,block(text(size:10pt,style:"italic",authors.enumerate().map(((i,a))=>[#super(str(i+1)) #units(a).join("; ") #a.at("address",default:"")]).join(linebreak()))))
    let info={
      for a in authors{
        if a.at("corresponding",default:false){block([*Corresponding author:* #a.name])}
        if has(a.at("email",default:"")){block([E-mail address: #a.email (#a.name)])}
        for k in ("orcid","present_address","note"){if has(a.at(k,default:"")){block([#a.name: #a.at(k)])}}
      }
    }
    if has(info){footnote(numbering:n=>[],info);counter(footnote).update(0)}
  }
  {
    if has(s("abstract")){block(above:8pt,below:5pt,text(size:10pt,[#strong([Abstract.]) #s("abstract")]))}
    if meta.keywords_list.len()>0{block(text(size:10pt,[#strong([Keywords.]) #meta.keywords_list.join("; ")]))}
    if has(g("msc_primary")) or has(g("msc_secondary")){block(text(size:10pt,[#strong([2020 MSC.]) #g("msc_primary") #g("msc_secondary")]))}
    slots.body
    s("tables");s("figures")
    if has(s("appendix")){
      pdf.artifact([#metadata(none)<jnva-appendix>])
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first()),n))
      show heading.where(level:1):h=>context{
        counter(math.equation).update(0)
        let n=counter(heading).at(h.location())
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      s("appendix")
    }
    if named{
      head([Funding],s("funding"))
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
    s("author-note")
    if mode=="complete" and (has(s("cover-letter")) or has(s("academic-highlights")) or has(s("reviewer-suggestions"))){
      pagebreak(weak:true)
      head([Cover letter],s("cover-letter"))
      head([Academic highlights],s("academic-highlights"))
      head([Suggested reviewers],s("reviewer-suggestions"))
    }else if has(s("cover-letter")) or has(s("academic-highlights")) or has(s("reviewer-suggestions")){block([The cover letter, academic highlights and reviewer suggestions are supplied separately.])}
  }
}
