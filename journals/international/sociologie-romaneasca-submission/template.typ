#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let ro=meta.lang_code=="ro"
  let fr=meta.lang_code=="fr"
  let T(en,ro-text,fr-text)=if ro{ro-text}else if fr{fr-text}else{en}
  let F=T("Figure","Figura","Figure")
  let TB=T("Table","Tabelul","Tableau")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:false,first-line-indent:(amount:1.25cm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:15.6pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:6pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Anexa","Annexe")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)={
    let manual=slots.at("bib_manual",default:none)
    if has(manual) or has(s("bibliography")){
      heading(level:1,numbering:none,n)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      render-bib(slots.bibliography)
    }
  }
  let part=meta.at("export_part",default:"main")
  align(center,text(weight:"bold",meta.title))
  let authorinfo()={
    if not meta.is_blind{
      set par(first-line-indent:0pt)
      for a in au{
        text(weight:"bold",a.name)
        parbreak()
        if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
        if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
        if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
      }
      if has(g("country")){[ #T("Country","Țară","Pays"): #g("country")];parbreak()}
      if has(s("author-biography")){s("author-biography")}
      s("correspondence")
    }
  }
  if part=="author-info"{
    authorinfo()
  }else{
    field("Abstract",s("abstract"))
    if meta.keywords_list.len()>0{
      parbreak()
      [*Keywords:* #meta.keywords_list.join(", ")]
    }
    field(T("Introduction","Introducere","Introduction"),s("introduction"))
    s("body")
    field(T("Conclusions","Concluzii","Conclusions"),s("conclusion"))
    s("tables")
    s("figures")
    if not meta.is_blind{
      field(T("Acknowledgements","Mulțumiri","Remerciements"),s("acknowledgements"))
    }
    if g("funding_status")=="none" or has(if meta.is_blind{s("anonymous-funding")}else{s("funding")}) {
    heading(level:1,numbering:none,T("Funding","Finanțare","Financement"))
    if meta.is_blind{
      if has(s("anonymous-funding")){s("anonymous-funding")}else if g("funding_status")=="none"{T([This research received no external funding.],[Această cercetare nu a primit finanțare externă.],[Cette recherche n'a reçu aucun financement externe.])}
    }else{
      if has(s("funding")){s("funding")}else if g("funding_status")=="none"{T([This research received no external funding.],[Această cercetare nu a primit finanțare externă.],[Cette recherche n'a reçu aucun financement externe.])}
    }
    }
    if g("conflict_status")=="none" or has(if meta.is_blind{s("anonymous-competing-interests")}else{s("competing-interests")}) {
    heading(level:1,numbering:none,T("Conflict of Interest","Conflict de interese","Conflits d’intérêts"))
    if meta.is_blind{
      if has(s("anonymous-competing-interests")){s("anonymous-competing-interests")}else if g("conflict_status")=="none"{T([The authors declare no conflict of interest.],[Autorii declară că nu există conflicte de interese.],[Les auteurs ne déclarent aucun conflit d’intérêts.])}
    }else{
      if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{T([The authors declare no conflict of interest.],[Autorii declară că nu există conflicte de interese.],[Les auteurs ne déclarent aucun conflit d’intérêts.])}
    }
    }
    field(T("Data Availability","Disponibilitatea datelor","Disponibilité des données"),if meta.is_blind{s("anonymous-data-availability")}else{s("data-availability")})
    field(T("AI Disclosure","Utilizarea inteligenței artificiale","Utilisation de l'intelligence artificielle"),s("ai-declaration"))
    field(T("Research Ethics","Etica cercetării","Éthique de la recherche"),s("ethics-statement"))
    s("figure-legends")
    bib-section(T("References","Bibliografie","Références"))
    appendix()
    if not meta.is_blind and au.len()>0{pagebreak(weak:true);heading(level:1,numbering:none,T("Author information","Date despre autori","Informations sur les auteurs"));authorinfo()}
  }
}
