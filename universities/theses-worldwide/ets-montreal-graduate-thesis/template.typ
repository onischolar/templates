#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let val(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none {d}else{str(x)}
  }
  let en=val("language")=="en"
  let tr(f,e)=if en {e}else{f}
  let doc=val("degree")=="doctoral"
  let proj=val("degree")=="project"
  let kind=if doc {[THÈSE]} else if proj {[RAPPORT DE PROJET]}else{[MÉMOIRE]}
  let degree=val("degree_name",d:if doc{"Ph. D."}else if proj{"M. Ing."}else{"M. Sc. A."})
  let title=meta.at("title",default:"")
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let candidate=names.first(default:"")
  let jury=val("jury").split("\n").filter(x=>x!="")
  let keywords=meta.at("keywords",default:"")
  let font=("Times New Roman",)+latin-serif
  let has-paper=("body","abstract","abstract-fr","abstract-en","appendix","bibliography","bib_manual").any(has)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let unnumbered(c)=is-top(c) and lower(c.body.fields().at("text",default:"")) in ("introduction","conclusion","recommandations","recommendations")
  let mark()=[#metadata(none) <ets-section-start>]
  let pn(fmt)=context {
    let p=here().page()
    let started=query(<ets-section-start>).any(m=>m.location().page()==p)
    let next-start=query(<ets-section-start>).any(m=>m.location().page()==p+1)
    let ended=query(<ets-section-end>).any(m=>m.location().page()==p)
    if not started and not (next-start and not ended) {
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},numbering(fmt,n))
    }
  }
  let newrecto()={ [#metadata(none) <ets-section-end>]; pagebreak(to:"odd",weak:true) }
  show:oni-academic-defaults
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:(inside:1.5in,outside:.75in,top:1.5in,bottom:.75in),numbering:none)
  set text(font:font,size:12pt,lang:if en{"en"}else{"fr"},top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:12pt,justify:true,first-line-indent:0pt)
  let licence=val("licence",d:"reserved")
  align(center,{
    set par(leading:4pt,spacing:4pt,justify:false)
    text(size:18pt,top-edge:18pt,title)
    v(1fr)
    if candidate!=""{text(size:16pt,top-edge:16pt,[par]);v(12pt);text(size:16pt,top-edge:16pt,candidate)}
    v(1fr)
    text(size:14pt,top-edge:14pt,{
      [#kind #if val("article_format")=="articles" and not proj {[PAR ARTICLES ]} PRÉSENTÉ#if doc {[E]} #if doc and val("partner")!="" {[EN COTUTELLE ]} À L’ÉCOLE DE TECHNOLOGIE SUPÉRIEURE]
      if doc and val("partner")!=""{linebreak();[ET À #upper(val("partner"))]}
      linebreak()
      [COMME EXIGENCE PARTIELLE À L’OBTENTION #if doc{[DU DOCTORAT EN]}else if proj{[DE LA MAÎTRISE AVEC PROJET EN]}else{[DE LA MAÎTRISE AVEC MÉMOIRE EN]}]
      if val("program")!=""{linebreak();upper(val("program"))}
      linebreak()
      degree
    })
    v(1fr)
    if val("date")!=""{text(size:14pt,top-edge:14pt,upper([Montréal, le #val("date")]))}
    v(1fr)
    text(size:14pt,top-edge:14pt,[ÉCOLE DE TECHNOLOGIE SUPÉRIEURE])
    linebreak()
    text(size:14pt,top-edge:14pt,[UNIVERSITÉ DU QUÉBEC])
    v(1fr)
    if candidate!=""{[#if licence=="cc"{[CC BY-NC-ND 4.0]}else{[© Tous droits réservés,]} #candidate#if val("year")!="" {[, #val("year")]}]}
    v(40pt)
  })
  if has-paper {
    pagebreak(weak:true)
    {
    v(1fr)
    set text(size:10pt)
    set par(leading:3pt,spacing:3pt)
    if licence=="cc" {[Cette licence Creative Commons CC BY-NC-ND 4.0 signifie qu’il est permis de diffuser, d’imprimer ou de sauvegarder sur un autre support une partie ou la totalité de cette œuvre à condition de créditer l’auteur, que ces utilisations soient faites à des fins non commerciales et que le contenu de l’œuvre n’ait pas été modifié.]}
    else{[© Tous droits réservés. Cette licence signifie qu’il est interdit de reproduire, d’enregistrer ou de diffuser en tout ou en partie, le présent document. Le lecteur qui désire imprimer ou conserver sur un autre media une partie importante de ce document, doit obligatoirement en demander l’autorisation à l’auteur.]}
    }
    newrecto()
    mark()
    {
      set par(leading:3pt,spacing:3pt,justify:false)
      align(center,{
        strong[PRÉSENTATION DU JURY]
        v(15pt)
        if doc{[CETTE THÈSE A ÉTÉ ÉVALUÉE]}else if proj{[CE RAPPORT DE PROJET A ÉTÉ ÉVALUÉ]}else{[CE MÉMOIRE A ÉTÉ ÉVALUÉ]}
        v(15pt)
        [PAR UN JURY COMPOSÉ DE :]
      })
      v(1fr)
      for member in jury {
        let bits=member.split("|")
        bits.first()
        if bits.len()>1{linebreak();bits.at(1)}
        v(18pt)
      }
      v(1fr)
      if not proj and val("defense_date")!=""{align(center,{
        if doc{[ELLE A FAIT L’OBJET D’UNE SOUTENANCE DEVANT JURY ET PUBLIC]}else{[IL A FAIT L’OBJET D’UNE SOUTENANCE DEVANT JURY ET PUBLIC]}
        v(12pt)
        [LE #upper(val("defense_date"))]
        v(12pt)
        [À L’ÉCOLE DE TECHNOLOGIE SUPÉRIEURE]
      })}
      v(50pt)
    }
    newrecto()
    set page(numbering:"I",header:pn("I"),header-ascent:52pt,footer:none)
    let front(n,c,pre:[],simple:false)={
      pagebreak(to:"odd",weak:true)
      mark()
      {
        set par(leading:3pt,spacing:6pt,justify:false)
        align(center,{
          pre
          if pre!=[]{v(12pt)}
          strong(n)
        })
        v(24pt)
      }
      if simple {
        set par(leading:3pt,spacing:8pt,justify:true)
        c
      }else{c}
      [#metadata(none) <ets-section-end>]
    }
    if not meta.is_blind and has("preface"){front(tr([AVANT-PROPOS],[FOREWORD]),s("preface"))}
    if not meta.is_blind and has("dedication"){front(tr([DÉDICACE],[DEDICATION]),s("dedication"))}
    let combined(xs)={let ys=xs.filter(x=>x not in(none,[],[ ])).dedup();if ys.len()>0{ys.join(parbreak())}else{none}}
    let thanks=combined((s("acknowledgements"),s("acknowledgements-en")))
    if not meta.is_blind and thanks!=none{front(tr([REMERCIEMENTS],[ACKNOWLEDGMENTS]),thanks)}
    let fr=combined((if not en{s("abstract")}else{none},s("abstract-fr"),s("extended-abstract")))
    let eng=combined((if en{s("abstract")}else{none},s("abstract-en")))
    let pre(t)={
      strong(t)
      if candidate!=""{v(12pt);candidate}
    }
    if fr not in (none,[],[ ]){front([RÉSUMÉ],{
      fr
      if val("keywords_fr")!=""{parbreak();[Mots-clés : #val("keywords_fr")]}else if not en and keywords not in (none,"",[],[ ]){parbreak();[Mots-clés : #keywords]}
    },pre:pre(if en and val("title_fr")!=""{val("title_fr")}else{title}),simple:true)}
    if eng not in (none,[],[ ]){front([ABSTRACT],{
      eng
      if val("keywords_en")!=""{parbreak();[Keywords: #val("keywords_en")]}else if en and keywords not in (none,"",[],[ ]){parbreak();[Keywords: #keywords]}
    },pre:pre(if not en and val("title_en")!=""{val("title_en")}else{title}),simple:true)}
    front(tr([TABLE DES MATIÈRES],[TABLE OF CONTENTS]),{
      align(right,[Page])
      set par(leading:3pt,spacing:3pt,justify:false)
      show outline.entry:e=>block(above:if e.level==1{12pt}else{0pt},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(e.prefix(),[#e.body() #box(width:1fr,repeat([.],gap:.1em)) #e.page()])))
      outline(title:none,depth:4,indent:18pt)
    },simple:true)
    for (k,n) in ((table,tr([LISTE DES TABLEAUX],[LIST OF TABLES])),(image,tr([LISTE DES FIGURES],[LIST OF FIGURES]))) {
      context if query(figure.where(kind:k,outlined:true)).len()>0{
        front(n,{align(right,[Page]);outline(title:none,target:figure.where(kind:k,outlined:true))},simple:true)
      }
    }
    if has("abbreviations"){front(tr([LISTE DES ABRÉVIATIONS, SIGLES ET ACRONYMES],[LIST OF ABBREVIATIONS AND ACRONYMS]),s("abbreviations"),simple:true)}
    if has("symbols"){front(tr([LISTE DES SYMBOLES ET UNITÉS DE MESURE],[LIST OF SYMBOLS AND UNITS OF MEASURE]),s("symbols"),simple:true)}
    newrecto()
    set page(numbering:"1",header:pn("1"),footer:none)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:tr([Chapitre],[Chapter]))
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(justify:false,leading:3pt,spacing:6pt)
    show heading:set block(width:100%,above:12pt,below:24pt,sticky:true)
    show heading.where(level:1):set heading(numbering:n=>[#tr([CHAPITRE],[CHAPTER]) #n])
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:24pt,sticky:true,align(center,{
      if it.numbering!=none{context counter(heading).display(it.numbering);linebreak();v(12pt)}
      upper(it.body)
    }))
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show heading.where(level:6):set heading(numbering:none,outlined:false)
    show heading.where(level:2):set heading(supplement:tr([Section],[Section]))
    set figure.caption(separator:[ ])
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:table):set figure(supplement:tr([Tableau],[Table]))
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:12pt,weight:"regular")
    show figure.caption:set par(leading:3pt,spacing:3pt,justify:false)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(center)
    show figure:set block(above:12pt,below:12pt)
    set table(align:left+top,inset:4pt)
    show table:set par(leading:6pt,spacing:6pt,justify:false)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    if has("body"){
      let first=true
      for c in seq(s("body")){
        if is-top(c){if not first{newrecto()};mark();reset()}
        first=false
        if unnumbered(c){
          show heading.where(level:1):set heading(numbering:none)
          c
          counter(heading).update(0)
        }else{c}
      }
    }
    if has("appendix"){
      newrecto()
      counter(heading).update(0)
      set heading(numbering:"I.1",supplement:tr([Annexe],[Appendix]))
      show heading.where(level:1):set heading(numbering:n=>[#tr([ANNEXE],[APPENDIX]) #numbering("I",n)])
      set figure(numbering:n=>[A #numbering("I",counter(heading).get().first())-#n])
      set math.equation(numbering:n=>[(A #numbering("I",counter(heading).get().first())-#n)])
      set par(leading:3pt,spacing:8pt)
      let nodes=seq(s("appendix"))
      if not nodes.any(is-top){mark();heading(level:1,tr([Compléments],[Supplementary material]))}
      let first=true
      for c in nodes{if is-top(c){if not first{newrecto()};mark();reset()};c;first=false}
    }
    if has("appendices"){
      newrecto()
      mark()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Appendice],[Appendix]))
      show heading.where(level:1):set heading(numbering:n=>[#tr([APPENDICE],[APPENDIX]) #numbering("A",n)])
      set par(leading:3pt,spacing:8pt)
      heading(level:1,tr([Compléments],[Supplementary material]))
      s("appendices")
    }
    if has("bibliography") or has("bib_manual"){
      newrecto()
      mark()
      heading(level:1,numbering:none,tr([LISTE DE RÉFÉRENCES BIBLIOGRAPHIQUES],[REFERENCES]))
      set par(leading:3pt,spacing:12pt,justify:false)
      if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:12pt)}else if has("bib_manual"){s("bib_manual")}
    }
    if has("additional-bibliography"){
      newrecto()
      mark()
      heading(level:1,numbering:none,tr([BIBLIOGRAPHIE],[BIBLIOGRAPHY]))
      set par(leading:3pt,spacing:12pt)
      s("additional-bibliography")
    }
  }
}
