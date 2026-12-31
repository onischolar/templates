#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let fi=meta.at("lang_code",default:"en")=="fi" or val("thesis_language")=="fi"
  let tr(a,b)=if fi {a}else{b}
  let degree=if val("degree")=="bachelor" {tr([Kandidaatintyö],[Bachelor's thesis])}else{tr([Diplomityö],[Master's thesis])}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")}else{()}
  let title=meta.title
  let size=tr(11pt,12pt)
  let lead=tr(8pt,8.7pt)
  let font=("Arial",)+latin-sans
  let purple=rgb("4E008E")
  let work=("abstract","abstract-en","abstract-fi","ai-disclosure","acknowledgements","abbreviations","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title in (none,[],""){degree}else{title},author:names)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:font,size:size,lang:tr("fi","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:true,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set page(margin:(left:20mm,right:20mm,top:18mm,bottom:25mm),header:none)
    set par(justify:false,leading:4pt,spacing:4pt)
    if named and has("cover-logo") {
      place(top+left,block(width:60mm,{
        show figure:set figure(numbering:none,outlined:false)
        show figure.caption:_=>none
        s("cover-logo")
      }))
    } else {place(top+left,text(size:15pt,fill:purple,weight:"bold",tr([Tampereen yliopisto],[Tampere University])))}
    align(right,{
      v(140pt)
      if names.len()>0 {block(text(size:18pt,names.join(", ")))}
      v(42pt)
      if title not in (none,[],"") {block(text(size:22pt,fill:purple,weight:"bold",upper(title)))}
      if val("subtitle") not in (none,"") {block(text(size:18pt,fill:purple,val("subtitle")))}
      v(1fr)
      set text(size:13pt)
      block(degree)
      if val("faculty") not in (none,"") {block(val("faculty"))}
      if named and val("examiner") not in (none,""){block([#tr([Tarkastaja:],[Examiner:]) #val("examiner")])}
      if named and val("examiner2") not in (none,""){block([#tr([Tarkastaja:],[Examiner:]) #val("examiner2")])}
      if val("date") not in (none,"") {block(val("date"))}
    })
  }
  if work {
    pagebreak(weak:true)
    set page(numbering:"i",header:context align(right,text(size:10pt,counter(page).display("i"))),footer:none)
    counter(page).update(1)
    set heading(numbering:none)
    show heading:set text(size:18pt,weight:"bold")
    show heading:set block(above:18pt,below:18pt,sticky:true)
    let abstract-page(k,local-fi,translated:false)=if has(k) {
      pagebreak(weak:true)
      heading(outlined:false,if local-fi{[TIIVISTELMÄ]}else{[ABSTRACT]})
      let loc(a,b)=if local-fi{a}else{b}
      set text(size:10pt,lang:loc("fi","en"))
      set par(leading:2pt,spacing:2pt,justify:false)
      if names.len()>0 or title not in (none,[],"") {block([#if names.len()>0 {names.join(", ")} #if names.len()>0 and title not in (none,[],""){[:]} #if translated and val("other_title") not in (none,""){val("other_title")}else{title}])}
      block(if val("degree")=="bachelor"{loc([Kandidaatintyö],[Bachelor's thesis])}else{loc([Diplomityö],[Master's thesis])})
      block(loc([Tampereen yliopisto],[Tampere University]))
      if val("programme") not in (none,""){block(val("programme"))}
      if val("date") not in (none,""){block(val("date"))}
      line(length:100%,stroke:.5pt)
      {
        set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:14.2pt)
        s(k)
      }
      if meta.keywords_list.len()>0 {block(above:18pt,[#loc([Avainsanat:],[Keywords:]) #meta.keywords_list.join(", ")])}
      if val("turnitin")=="confirmed" {block(above:18pt,loc([Tämän julkaisun alkuperäisyys on tarkastettu Turnitin Originality Check -ohjelmalla.],[The originality of this thesis has been checked using the Turnitin Originality Check service.]))}
    }
    abstract-page(if not has("abstract") and has(if fi{"abstract-fi"}else{"abstract-en"}){if fi{"abstract-fi"}else{"abstract-en"}}else{"abstract"},fi)
    if fi {abstract-page("abstract-en",false,translated:true)}else{abstract-page("abstract-fi",true,translated:true)}
    if val("ai_used") in ("yes","no") or has("ai-disclosure") {
      pagebreak(weak:true)
      heading(outlined:false,tr([TEKOÄLYN KÄYTTÖ OPINNÄYTTEESSÄ],[USE OF AI IN THESIS]))
      set text(size:10pt)
      set par(justify:false,leading:2pt,spacing:8pt)
      block(tr([Opinnäytteessäni on käytetty tekoälysovelluksia:],[I have utilised AI tools in my thesis:]))
      block([#if val("ai_used")=="no"{[☒]}else{[☐]} #tr([Ei],[No])])
      block([#if val("ai_used")=="yes"{[☒]}else{[☐]} #tr([Kyllä],[Yes])])
      if has("ai-disclosure"){s("ai-disclosure")}
      if val("ai_used") in ("yes","no"){block(above:20pt,tr([Olen tietoinen siitä, että olen täysin vastuussa koko opinnäytteeni sisällöstä, mukaan lukien osat, joissa on hyödynnetty tekoälyä, ja hyväksyn vastuun mahdollisista eettisten ohjeiden rikkomuksista.],[I acknowledge that I am fully responsible for the entire content of my thesis, including the parts generated by AI, and accept accountability for any violations of ethical standards.]))}
    }
    if named and has("acknowledgements"){pagebreak(weak:true);heading(outlined:false,tr([ALKUSANAT],[PREFACE]));s("acknowledgements")}
    let chap=tr([Luku],[Chapter])
    let app=tr([Liite],[Appendix])
    context if query(heading.where(outlined:true)).len()>0 {
      pagebreak(weak:true)
      heading(outlined:false,tr([SISÄLLYSLUETTELO],[CONTENTS]))
      outline(title:none,depth:3,indent:17pt)
    }
    if val("lists") in ("figures","both") {pagebreak(weak:true);heading(outlined:false,tr([KUVALUETTELO],[LIST OF FIGURES]));outline(title:none,target:figure.where(kind:image,outlined:true))}
    if val("lists")=="both" {pagebreak(weak:true);heading(outlined:false,tr([TAULUKKOLUETTELO],[LIST OF TABLES]));outline(title:none,target:figure.where(kind:table,outlined:true))}
    if has("abbreviations"){pagebreak(weak:true);heading(outlined:false,tr([LYHENTEET JA MERKINNÄT],[LIST OF SYMBOLS AND ABBREVIATIONS]));s("abbreviations")}
    pagebreak(weak:true)
    set page(numbering:"1",header:context align(right,text(size:10pt,counter(page).display("1"))),footer:none)
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:chap)
    show heading.where(level:1):set heading(numbering:"1.")
    show heading.where(level:1):set block(above:0pt,below:42pt,sticky:true)
    show heading.where(level:1):h=>{pagebreak(weak:true);v(42pt);upper(h)}
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:18pt,below:12pt,sticky:true)
    show heading.where(level:3):set text(size:14pt)
    show heading.where(level:3):set block(above:18pt,below:12pt,sticky:true)
    show heading.where(level:4):set text(size:if fi{11pt}else{12pt},weight:"bold",style:"italic")
    show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:if fi{11pt}else{12pt},weight:"regular")
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:10pt,below:6pt,sticky:true)
    set figure(numbering:"1",gap:6.5pt)
    show figure.caption:set text(size:size,style:"italic")
    show figure.caption:set par(leading:3pt,spacing:3pt,justify:false)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Kuva],[Figure]))
    show figure.caption:c=>context [#if c.numbering!=none {strong([#c.supplement #numbering(c.numbering,..c.counter.at(c.location())).])} #c.body]
    set table(inset:3pt,align:left+top)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    show table.cell:set text(size:10pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body"){s("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([LÄHTEET],[REFERENCES]))
      render-bib(s("bibliography"),size:size,leading:3pt,entry-spacing:6pt,hanging-indent:14pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:app)
      show heading.where(level:1):set heading(numbering:n=>[#upper(app) #numbering("A",n):],supplement:none)
      s("appendix")
    }
  }
}
