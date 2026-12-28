#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code",default:"en") in ("nb","no") or meta.at("thesis_language",default:"") == "nb" { "abstract-nb" } else { "abstract-en" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)=meta.at(k,default:"")
  let filled(k)=val(k) not in (none,"")
  let nb=meta.at("lang_code",default:"en") in ("nb","no") or val("thesis_language")=="nb"
  let tr(a,b)=if nb{a}else{b}
  let doctoral=val("degree")=="doctoral"
  let bachelor=val("degree")=="bachelor"
  let degree=if doctoral{tr([Avhandling],[Dissertation])}else if bachelor{tr([Bacheloroppgave],[Bachelor's thesis])}else{tr([Masteroppgave],[Master's thesis])}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(x=>x!="")}else{()}
  let title=meta.title
  let sz=if doctoral{11pt}else{12pt}
  let lead=if doctoral{4.2pt}else{8.7pt}
  let sans=("Arial",)+latin-sans
  let serif=("Times New Roman",)+latin-serif
  let university=tr([UiT Norges arktiske universitet],[UiT The Arctic University of Norway])
  let chap=tr([Kapittel],[Chapter])
  let app=tr([Vedlegg],[Appendix])
  let work=("abstract","abstract-en","abstract-nb","acknowledgements","body","papers","bibliography","appendix").any(has)
  let artwork(k)={
    show figure:set figure(numbering:none,outlined:false)
    show figure.caption:_=>none
    show figure:set align(left)
    s(k)
  }
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if title in (none,[],""){degree}else{title},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:serif,size:sz,lang:tr("nb","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+12pt,justify:false,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set page(margin:(top:25mm,bottom:12mm,left:27mm,right:25mm))
    set text(font:sans,size:11pt)
    set par(leading:4pt,spacing:4pt,justify:false)
    if named and has("cover-logo"){place(top+left,dx:-12mm,dy:-10mm,block(width:85mm,artwork("cover-logo")))}
    else{place(top+left,dx:-12mm,dy:-10mm,text(size:14pt,fill:rgb("064561"),weight:"bold",university))}
    v(if doctoral and not nb{78pt}else{63pt})
    if filled("faculty"){block(text(size:if nb and not doctoral{12pt}else{11pt},val("faculty")))}
    v(16pt)
    if title not in (none,[],""){block(text(size:14pt,weight:"bold",title))}
    if filled("subtitle"){block(text(size:if doctoral and not nb{11pt}else{12pt},val("subtitle")))}
    if bachelor and filled("candidate_no"){block(text(size:10pt,str(val("candidate_no"))))}
    else if names.len()>0{block(text(size:10pt,names.join(", ")))}
    block(text(size:10pt,{
      if doctoral{if filled("programme"){[#tr([Avhandling levert for graden],[A dissertation for the degree of]) #val("programme")]}else{degree}}
      else if bachelor{[#degree #if filled("programme"){val("programme")}]}
      else{if filled("programme"){[#tr([Masteroppgave i],[Master's thesis in]) #val("programme")]}else{degree}}
      if not doctoral and filled("course_code"){[, #val("course_code")]}
      if bachelor and filled("semester"){[, #val("semester")]}
      if filled("date"){[, #val("date")]}
    }))
    if named and has("cover-artwork"){
      v(24pt)
      block(width:100%,artwork("cover-artwork"))
    }
  }
  if work{
    pagebreak(weak:true)
    set heading(numbering:none)
    show heading:set text(font:sans,weight:"bold",size:17pt)
    show heading:set block(above:12pt,below:14.8pt,sticky:true)
    let intro(k,h)=if has(k){heading(outlined:false,h);s(k);pagebreak(weak:true)}
    if has("abstract"){
      heading(outlined:false,tr([Sammendrag],[Abstract]))
      s("abstract")
      if meta.keywords_list.len()>0{block([#tr([Nøkkelord:],[Keywords:]) #meta.keywords_list.join(", ")])}
      pagebreak(weak:true)
    }
    intro("abstract-en",[Abstract])
    intro("abstract-nb",[Sammendrag])
    context if query(heading.where(outlined:true)).len()>0{
      {
        set text(font:sans,size:13pt)
        heading(outlined:false,tr([Innholdsfortegnelse],[Table of Contents]))
      }
      {
        set par(leading:if doctoral{3pt}else{5pt},spacing:if doctoral{3pt}else{8pt})
        outline(title:none,depth:3,indent:12pt)
      }
    }
    if val("lists")=="both"{
      heading(outlined:false,tr([Tabelliste],[List of Tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
    }
    if val("lists") in ("figures","both"){
      heading(outlined:false,tr([Figurliste],[List of Figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
    }
    if named and has("acknowledgements"){
      pagebreak(weak:true)
      heading(outlined:false,tr([Forord],[Foreword]))
      s("acknowledgements")
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer-descent:if doctoral{7.6pt}else{2pt},footer:context{
      let n=counter(page).get().first()
      let end=query(<uit-main-end>)
      let total=if end.len()>0{counter(page).at(end.first().location()).first()}else{n}
      align(center,text(size:sz,if doctoral{str(n)}else{tr([Side #n av #total],[Page #n of #total])}))
    })
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:chap)
    show heading.where(level:1):set text(size:17pt)
    show heading.where(level:1):set block(above:12pt,below:14.8pt,sticky:true)
    show heading.where(level:2):set text(size:15pt)
    show heading.where(level:2):set block(above:12pt,below:8pt,sticky:true)
    show heading.where(level:3):set text(size:13pt)
    show heading.where(level:3):set block(above:12pt,below:8pt,sticky:true)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:sz)
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:12pt,below:8pt,sticky:true)
    set figure(numbering:"1",gap:6pt)
    show figure.caption:set text(font:sans,size:9pt)
    show figure.caption:set figure.caption(separator:[ - ])
    show figure.caption:set par(leading:2pt,spacing:2pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,context [#if c.numbering!=none{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())) -]} #c.body]))
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set par(leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body"){s("body")}
    if not doctoral and has("papers") {block(width:100%,above:6pt,below:6pt,tr([De separate artiklene inngår i doktoravhandlingen. Velg doktorgrad.],[The separate papers are included in the doctoral dissertation. Select Doctoral as the degree type.]))}
    if doctoral and has("papers"){
      pagebreak(weak:true)
      {set heading(numbering:none);s("papers")}
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(level:1,numbering:none,supplement:chap,tr([Referanseliste],[Works cited]))
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead+12pt,hanging-indent:14pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:app)
      show heading.where(level:1):set heading(numbering:n=>[#app #numbering("A",n)],supplement:none)
      s("appendix")
    }
    [#metadata(none)<uit-main-end>]
    if named and has("back-artwork"){
      pagebreak(weak:true)
      set page(numbering:none,footer:none,header:none)
      v(1fr)
      artwork("back-artwork")
    }
  }
}
