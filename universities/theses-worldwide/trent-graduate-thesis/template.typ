#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center)
  let lang=meta.at("lang",default:"en-US").split("-").first()
  let french=lang=="fr"
  let tr(en,fr)=if french{fr}else{en}
  let filled(v)=v not in (none,"",[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if filled(x){x}else{default}
  }
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctor{tr("Doctor of Philosophy","doctorat en philosophie")}else{tr("Master of Arts","maîtrise ès arts")})
  let faculty=get("faculty",default:tr("Faculty of Arts and Science","Faculté des arts et des sciences"))
  let campus=get("campus",default:tr("Peterborough, Ontario, Canada","Peterborough (Ontario), Canada"))
  let date=get("convocation")
  let year=get("copyright_year",default:if filled(date){date.split(" ").last()}else{""})
  let b=slot("bibliography")
  let bib=filled(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","accompanying-material","copyright-permissions","appendix").any(has) or bib
  let full=main or ("abstract","preface","acknowledgements","dedication","illustrations","abbreviations","symbols","glossary").any(has)
  let leading=15.6pt
  let single=1.8pt
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,move(dx:-18pt,counter(page).display(f)))
  let t(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer:none)
  {
    set par(leading:leading,spacing:leading,first-line-indent:0pt)
    align(center,{
      v(40pt)
      if filled(meta.title){upper(meta.title)}
      if full or filled(get("degree")){
        v(45pt)
        if french{
          if doctor{[Thèse présentée au Comité des études supérieures]}
          else{[Mémoire présenté au Comité des études supérieures]}
          parbreak()
          [en vue de l'obtention du grade de #degree]
          parbreak()
          [à la #faculty]
        }else{
          [A Thesis Submitted to the Committee on Graduate Studies]
          parbreak()
          [in Partial Fulfillment of the Requirements for the Degree of #degree]
          parbreak()
          [in the #faculty]
        }
        v(55pt)
      }else if filled(meta.title){v(25pt)}
      [TRENT UNIVERSITY]
      parbreak()
      campus
      if named and filled(author){
        parbreak()
        if filled(get("cc_license")){
          [#author #year]
          parbreak()
          text(size:10pt,[
            #tr("Copyright notice: This document is licensed under the Creative Commons","Avis de droit d’auteur : Ce document est sous licence Creative Commons") #get("cc_license").
          ])
          if filled(get("cc_terms")){parbreak();text(size:10pt,get("cc_terms"))}
        }else{[© #tr("Copyright by","Droit d’auteur :") #author #year]}
      }
      if filled(get("program")){parbreak();get("program")}
      if filled(date){parbreak();date}
    })
  }
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:14pt)
    counter(page).update(2)
    jump()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      it
    }))
    if has("abstract"){
      t(tr([ABSTRACT],[RÉSUMÉ]))
      align(center,{
        if filled(meta.title){meta.title;parbreak()}
        if filled(author){author}
      })
      v(leading)
      slot("abstract")
      let keywords=meta.at("keywords",default:())
      if keywords!=none and keywords.len()>0{
        parbreak()
        [#tr("Keywords:","Mots-clés :") #keywords]
      }
      jump()
    }
    let front(k,c)=if has(k){t(c);slot(k);jump()}
    front("preface",tr([Preface],[Préface]))
    if named{
      front("acknowledgements",tr([Acknowledgements],[Remerciements]))
      front("dedication",tr([Dedication],[Dédicace]))
    }
    let toc(sel)={
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:4,indent:18pt)
    }
    if main{
      t(tr([Table of Contents],[Table des matières]),listed:false)
      toc(heading.where(outlined:true))
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      t(c)
      toc(sel)
      jump()
    }
    list(tr([List of Figures],[Liste des figures]),figure.where(kind:image,outlined:true))
    list(tr([List of Tables],[Liste des tableaux]),figure.where(kind:table,outlined:true))
    front("illustrations",tr([List of Illustrations],[Liste des illustrations]))
    front("abbreviations",tr([List of Abbreviations],[Liste des abréviations]))
    front("symbols",tr([List of Symbols],[Liste des symboles]))
    front("glossary",tr([Glossary],[Glossaire]))
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:14pt)
      counter(page).update(1)
      jump()
      set par(first-line-indent:(amount:36pt,all:true))
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:tr([Section],[Section]))
      show heading.where(level:1):set heading(supplement:tr([Chapter],[Chapitre]))
      show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if it.numbering!=none{
          context numbering(it.numbering,..counter(heading).at(it.location()))
          [ ]
        }
        it.body
      }))
      set table(align:left+top)
      set figure(gap:8pt)
      show figure.where(kind:table):set figure.caption(position:bottom)
      show figure:set block(above:leading,below:leading)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:it=>block(width:100%,align(left,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        it
      }))
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
      let chapters(c)=for x in seq(c){
        if major(x){jump()}
        x
      }
      if has("introduction"){
        if not seq(slot("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        jump()
        if not seq(slot("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){jump();t([Notes]);slot("endnotes")}
      if has("accompanying-material"){
        jump()
        t(tr([Accompanying Material],[Documents complémentaires]))
        slot("accompanying-material")
      }
      if has("copyright-permissions"){
        jump()
        t(tr([Copyright Permissions],[Autorisations de reproduction]))
        slot("copyright-permissions")
      }
      if bib{
        jump()
        t(tr([Bibliography],[Bibliographie]))
        render-bib(b,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Appendix],[Annexe]))
        show heading.where(level:1):set heading(supplement:tr([Appendix],[Annexe]))
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:1):it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,[
          #tr("Appendix","Annexe") #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        if not seq(slot("appendix")).any(major){heading(level:1,tr([Supplementary Material],[Documents complémentaires]))}
        chapters(slot("appendix"))
      }
    }
  }
}
