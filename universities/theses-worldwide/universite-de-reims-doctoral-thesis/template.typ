#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let en=val("language")=="en"
  let tr(f,e)=if en {e}else{f}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in ("",none))}else{()}
  let candidate=if not named {[]}
    else if val("author_display")!="" {val("author_display")}
    else {names.join(linebreak())}
  let title=meta.at("title",default:"")
  let school=[UNIVERSITÉ DE REIMS CHAMPAGNE-ARDENNE]
  let joint=val("degree")=="joint"
  let printed=val("print_mode")=="print"
  let split-toc=val("toc_mode")=="both"
  let sans=latin-sans
  let font=if val("font_mode")=="sans" {latin-sans}else{latin-serif}
  let margin=(left:25mm,right:25mm,top:15mm,bottom:20mm)
  let lead=if val("spacing")=="onehalf" {6pt}else{2.5pt}
  let with-paper=("abstract","abstract-fr","abstract-en","dedication","acknowledgements","extended-abstract","abbreviations","body","bibliography","appendix","index","declaration").any(has)
  let fr=if has("abstract-fr"){s("abstract-fr")}else if not en {s("abstract")}else{none}
  let eng=if has("abstract-en"){s("abstract-en")}else if en {s("abstract")}else{none}
  let kfr=if val("keywords_fr")!="" {val("keywords_fr")}else if not en {meta.keywords}else{none}
  let ken=if val("keywords_en")!="" {val("keywords_en")}else if en {meta.keywords}else{none}
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {[Thèse]}else{title},author:names)
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:font,size:12pt,lang:if en {"en"}else{"fr"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:0pt)
  let cover()=page(paper:"a4",margin:(left:13mm,right:13mm,top:12mm,bottom:18mm),numbering:none,{
    set text(font:sans,size:11pt)
    set par(justify:false,leading:2pt,spacing:5pt,first-line-indent:0pt)
    grid(columns:(1fr,1fr),align:left+top,gutter:10pt,
      text(size:16pt,weight:"bold",fill:rgb("#73324d"))[Écoles doctorales],
      align(right,text(size:14pt,weight:"bold",fill:rgb("#82352a"))[Université de Reims#linebreak()Champagne-Ardenne]))
    align(center,{
      text(size:11pt,weight:"bold",school)
      if joint and val("partner")!="" {linebreak();text(weight:"bold",val("partner"))}
      if val("doctoral_school")!="" {v(8pt);text(size:11pt,weight:"bold",[ÉCOLE DOCTORALE #upper(val("doctoral_school"))])}
      v(8mm)
      text(size:22pt,weight:"bold")[THÈSE]
      v(1fr)
      [Pour obtenir le grade de]
      linebreak()
      text(weight:"bold")[DOCTEUR DE L’UNIVERSITÉ DE REIMS CHAMPAGNE-ARDENNE]
      if val("discipline")!="" {v(4pt);text(weight:"bold",style:"italic",[Discipline : #val("discipline")])}
      if val("specialty")!="" {linebreak();text(weight:"bold",style:"italic",[Spécialité : #val("specialty")])}
      v(1fr)
      [Présentée et soutenue publiquement par]
      if candidate not in (none,"",[],[ ]) {v(7pt);text(size:15pt,weight:"bold",candidate)}
      if val("date")!="" {v(7pt);val("date")}
      v(10pt)
      line(length:100%,stroke:.5pt)
      block(width:100%,above:6pt,below:6pt,text(size:14pt,weight:"bold",title))
      line(length:100%,stroke:.5pt)
      if named and val("supervisor")!="" {
        v(6pt)
        [Thèse dirigée par #strong(val("supervisor")) #if joint and val("co_supervisor")!="" {[#(" / ")#strong(val("co_supervisor"))]}]
      }
      if named and not joint and val("co_supervisor")!="" {linebreak();[Co-encadrée par #strong(val("co_supervisor"))]}
      v(1fr)
      if named and val("jury")!="" {strong[JURY]}
    })
    if named and val("jury")!="" {
      let rows=val("jury").replace("\n",";").split(regex("\\s*;\\s*")).filter(x=>x!="").map(x=>{
        let a=x.split(regex("\\s*\\|\\s*"))
        if a.len() <= 2 {(grid.cell(colspan:3,a.first()),a.at(1,default:""))}
        else {(a.first(),a.at(1,default:""),a.at(2,default:""),a.at(3,default:""))}
      }).flatten()
      set text(size:9pt)
      grid(columns:(1.1fr,.8fr,1.5fr,.85fr),gutter:6pt,row-gutter:3pt,align:left+top,..rows)
    }
    v(7mm)
  })
  if printed and with-paper {cover()}
  cover()
  if with-paper {
    set page(paper:"a4",margin:margin,numbering:"1",number-align:right+bottom)
    pagebreak(weak:true)
    if printed {counter(page).update(2)}
    let head(t)=block(width:100%,above:0pt,below:15pt,text(size:16pt,weight:"bold",t))
    let keys(k,l)=if k not in (none,"",[],[ ]) {parbreak();[#strong(l) #k]}
    let address()=if val("research_unit")!="" or val("laboratory_address")!="" {v(12pt);val("research_unit");linebreak();val("laboratory_address")}
    let front(k,h)=if has(k) {head(h);s(k);pagebreak(weak:true)}
    if named {front("dedication",tr([Dédicace],[Dedication]));front("acknowledgements",tr([Remerciements],[Acknowledgements]))}
    if fr not in (none,[],[ ]) {
      head([Résumé])
      if en and val("title_fr")!="" {strong(val("title_fr"));parbreak()}
      fr
      keys(kfr,[Mots-clés :])
      address()
      pagebreak(weak:true)
    }
    if eng not in (none,[],[ ]) {
      head([Abstract])
      if not en and val("title_en")!="" {strong(val("title_en"));parbreak()}
      eng
      keys(ken,[Keywords:])
      if fr in (none,[],[ ]) {address()}
      pagebreak(weak:true)
    }
    front("extended-abstract",[Résumé substantiel en français])
    set heading(numbering:"1.1",supplement:[Section])
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:15pt)
    show heading:set par(justify:false,leading:lead)
    context if query(heading.where(outlined:true)).len()>0 {
      head(if split-toc {[Sommaire]}else{[Table des matières]})
      show outline.entry:set block(above:0pt,below:5pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:if split-toc {1}else{6})
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      head(tr([Table des illustrations],[List of figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      head(tr([Liste des tableaux],[List of tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Liste des abréviations],[Abbreviations]))
    set figure(gap:7pt,numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Tableau],[Table]))
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.caption:set text(size:11pt)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%)
    show figure:set block(above:12pt,below:12pt)
    show table.cell:set text(size:10pt)
    set table(align:left+top,inset:4pt)
    show footnote.entry:set text(size:10pt)
    set math.equation(numbering:"(1)")
    if has("body") {
      show heading.where(level:1):it=>{pagebreak(weak:true);it}
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Bibliographie],[References]))
      set par(justify:false)
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:6pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Annexe],[Appendix]) #numbering("A",..n)]}else{numbering("A.1",..n)}
      },supplement:tr([Annexe],[Appendix]))
      show heading.where(level:1):it=>{pagebreak(weak:true);it}
      s("appendix")
    }
    if has("index") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,[Index])
      s("index")
    }
    if split-toc {
      context if query(heading.where(outlined:true)).len()>0 {
        pagebreak(weak:true)
        head([Table des matières])
        show outline.entry:set block(above:0pt,below:5pt)
        show outline.entry.where(level:1):set text(weight:"bold")
        outline(title:none,depth:6)
      }
    }
    if named and has("declaration") {
      pagebreak(weak:true)
      head([Serment doctoral d’intégrité scientifique])
      s("declaration")
    }
    if fr not in (none,[],[ ]) or eng not in (none,[],[ ]) {
      pagebreak(weak:true)
      set page(numbering:none,header:none,footer:none,margin:(left:13mm,right:13mm,top:12mm,bottom:18mm))
      set text(font:sans,size:10pt)
      set par(justify:true,leading:2.5pt,spacing:4pt)
      let ctitle(t)={
        line(length:100%,stroke:.5pt)
        block(width:100%,above:5pt,below:5pt,text(size:12pt,weight:"bold",t))
        line(length:100%,stroke:.5pt)
      }
      if fr not in (none,[],[ ]) {
        ctitle(if en and val("title_fr")!="" {val("title_fr")}else{title})
        fr
        v(5pt)
        line(length:100%,stroke:.4pt)
        keys(kfr,[Mots-clés :])
        line(length:100%,stroke:.4pt)
      }
      if eng not in (none,[],[ ]) {
        v(12pt)
        ctitle(if not en and val("title_en")!="" {val("title_en")}else{title})
        eng
        v(5pt)
        line(length:100%,stroke:.4pt)
        keys(ken,[Keywords:])
        line(length:100%,stroke:.4pt)
      }
      if val("discipline")!="" {v(8pt);text(weight:"bold",style:"italic",[Discipline : #val("discipline")])}
      if val("specialty")!="" {linebreak();text(weight:"bold",style:"italic",[Spécialité : #val("specialty")])}
      v(1fr)
      align(right,{
        text(size:10pt,weight:"bold",school)
        if val("research_unit")!="" {linebreak();val("research_unit")}
        if val("laboratory_address")!="" {linebreak();val("laboratory_address")}
      })
    }
  }
}
