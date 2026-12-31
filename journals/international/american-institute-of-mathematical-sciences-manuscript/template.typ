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
  let current(a)=if has(a.at("present_address",default:"")){("Current address: "+a.present_address,)}else{()}
  let all-units=authors.map(a=>units(a)+current(a)).flatten().dedup()
  let marks(a)=(units(a)+current(a)).map(u=>str(all-units.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:126pt,y:104pt),numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.rem(n,2)==1{if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      let fit=r.clusters()
      pdf.artifact(align(center,text(size:8pt,if fit.len()>90{fit.slice(0,90).join("")+"…"}else{r})))
    }
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:1em,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:10pt,weight:"regular")
  show heading.where(level:1):smallcaps
  show heading.where(level:3):set text(weight:"regular",style:"italic")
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
    if has(g("submission_date")){block([Date: #g("submission_date")])}
    if has(g("msc_primary")) or has(g("msc_secondary")){block([#strong([#labels.at(1):]) #g("msc_primary") #g("msc_secondary")])}
    if meta.keywords_list.len()>0{block([#strong([#labels.at(2):]) #meta.keywords_list.join(", ")])}
    if named and has(s("funding")){s("funding")}
    if named and has(g("translator")){block([Translator: #g("translator")])}
    let co=authors.filter(a=>a.at("corresponding",default:false))
    if co.len()>0{block([*Corresponding author:* #co.map(a=>a.name).join(", ")])}
  }
  
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:14pt,strong(text(size:12pt,meta.title))))
  }
  title-block()
  if mode=="supplement"{head([Supplementary material],s("supplementary"));if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")};return}
  if mode=="cover-letter"{
    if named{block(authors.map(a=>a.name).join(", "));head([Cover letter],s("cover-letter"))}
    return
  }
  if named{
    align(center,block(above:4pt,text(size:10pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ",last:" and "))))
    for (i,u) in all-units.enumerate(){block(above:2pt,text(size:9pt,[#super(str(i+1)) #u]))}
    for a in authors{
      let fields=(a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
      if fields.len()>0{block(above:2pt,text(size:9pt,[#a.name: #fields.join("; ")]))}
    }
    s("title-note");s("author-note")
    if has(g("dedication")){align(center,emph(g("dedication")))}
  }
  {
    if has(s("abstract")){block(inset:(x:24pt),above:8pt,below:10pt,text(size:9pt,[#strong([#labels.at(0).]) #s("abstract")]))}
    if has(front-note){footnote(numbering:n=>[],front-note);counter(footnote).update(0)}
    slots.body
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
    head([Use of Generative-AI tools declaration],s("ai-declaration"))
    if named{
      head([#labels.at(3)],s("acknowledgements"))
      head([#labels.at(4)],s("author-contributions"))
    }
    head([#labels.at(5)],safe("data-availability"))
    head([#labels.at(6)],safe("competing-interests"))
    if mode!="complete" and has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[#labels.at(8)]
      if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
  }
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);head([Supplementary material],s("supplementary"))}
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);head([Cover letter],s("cover-letter"))}else{block([The cover letter is supplied separately.])}
  }
}
