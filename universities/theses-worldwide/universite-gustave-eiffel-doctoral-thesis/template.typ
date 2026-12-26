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
  let school=[Université Gustave Eiffel]
  let joint=val("degree")=="joint"
  let sans=latin-sans
  let navy=rgb("#002b53")
  let margin=(left:25mm,right:25mm,top:15mm,bottom:20mm)
  let lead=if val("spacing")=="onehalf" {6pt}else{2.5pt}
  let with-paper=("abstract","abstract-fr","abstract-en","dedication","acknowledgements","extended-abstract","abbreviations","body","sources","bibliography","appendix","index").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {[Thèse de doctorat]}else{title},author:names)
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:latin-serif,size:12pt,lang:if en {"en"}else{"fr"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+5pt,first-line-indent:0pt)
  page(paper:"a4",margin:(left:25mm,right:25mm,top:8mm,bottom:12mm),numbering:none,
    background:align(top+center,rect(width:210mm,height:25mm,fill:navy,stroke:none)),{
      set text(font:sans,size:10pt)
      set par(justify:false,leading:2pt,spacing:4pt,first-line-indent:0pt)
      align(center,text(size:24pt,fill:white,weight:"bold")[THÈSE DE DOCTORAT])
      v(16mm)
      align(left,block(width:102mm,height:34mm,inset:8pt,stroke:.5pt+navy,
        align(center+horizon,text(fill:navy,size:18pt,weight:"bold",school))))
      v(6mm)
      align(center,{
        text(size:20pt,fill:navy,weight:"bold",title)
        if val("subtitle")!="" {linebreak();text(size:14pt,fill:navy,val("subtitle"))}
        v(9mm)
        text(size:12pt,weight:"bold",[Thèse de doctorat de l’Université Gustave Eiffel])
        if joint and val("partner")!="" {linebreak();text(size:12pt,weight:"bold",[et de #val("partner")])}
        if val("doctoral_school")!="" {v(7pt);val("doctoral_school")}
        if val("discipline")!="" {linebreak();val("discipline")}
        v(8mm)
        if val("research_unit")!="" {[Thèse préparée dans la ou les unités de recherche #strong(val("research_unit"))];linebreak()}
        if named and val("supervisor")!="" {[sous la direction de #strong(val("supervisor"))];linebreak()}
        if named and val("co_supervisor")!="" {[en co-direction avec #strong(val("co_supervisor"))];linebreak()}
        if named and val("co_advisor")!="" {[en co-encadrement avec #strong(val("co_advisor"))];linebreak()}
        if named and val("industry_supervisor")!="" {[en co-supervision avec #strong(val("industry_supervisor"))];linebreak()}
        v(5mm)
        if val("date")!="" {
          text(size:12pt,weight:"bold",[Thèse soutenue à #if val("defence_place")!="" {val("defence_place")}else{school}, le #val("date"), par])
        }
      })
      if candidate not in (none,"",[],[ ]) {v(5mm);v(1fr);align(right,text(size:20pt,weight:"bold",fill:navy,candidate))}
      v(1fr)
      if named and val("jury")!="" {
        text(weight:"bold",size:12pt,fill:navy)[Composition du jury]
        linebreak()
        text(fill:navy)[Membres du jury avec voix délibérative :]
        v(7pt)
        let rows=val("jury").replace("\n",";").split(regex("\\s*;\\s*")).filter(x=>x!="").map(x=>{
          let a=x.split(regex("\\s*\\|\\s*"))
          (a.first(),a.at(1,default:""))
        }).flatten()
        grid(columns:(1fr,47mm),gutter:6pt,row-gutter:2pt,align:left+top,..rows)
      }
      v(7mm)
    })
  if with-paper {
    set page(paper:"a4",margin:margin,numbering:"1",number-align:center+bottom)
    pagebreak(weak:true)
    let head(t)=block(width:100%,above:0pt,below:15pt,text(size:16pt,weight:"bold",t))
    let fr=if has("abstract-fr"){s("abstract-fr")}else if not en {s("abstract")}else{none}
    let eng=if has("abstract-en"){s("abstract-en")}else if en {s("abstract")}else{none}
    if fr not in (none,[],[ ]) {
      if en and val("title_fr")!="" {head(val("title_fr"))}
      head([Résumé])
      fr
      let keys=if val("keywords_fr")!="" {val("keywords_fr")}else if not en {meta.keywords}else{none}
      if keys not in (none,"",[],[ ]) {parbreak();[#strong[Mots-clés :] #keys]}
      if val("laboratory_address")!="" {v(12pt);block(width:100%,[#strong[Unité de recherche :] #val("research_unit") #linebreak() #val("laboratory_address")])}
      pagebreak(weak:true)
    }
    if eng not in (none,[],[ ]) {
      if not en and val("title_en")!="" {head(val("title_en"))}
      head([Abstract])
      eng
      let keys=if val("keywords_en")!="" {val("keywords_en")}else if en {meta.keywords}else{none}
      if keys not in (none,"",[],[ ]) {parbreak();[#strong[Keywords:] #keys]}
      if fr in (none,[],[ ]) and val("laboratory_address")!="" {v(12pt);block(width:100%,[#strong[Unité de recherche :] #val("research_unit") #linebreak() #val("laboratory_address")])}
      pagebreak(weak:true)
    }
    let front(k,h)=if has(k) {head(h);s(k);pagebreak(weak:true)}
    if named {front("dedication",tr([Dédicace],[Dedication]));front("acknowledgements",tr([Remerciements],[Acknowledgements]))}
    front("extended-abstract",[Résumé substantiel en français])
    set heading(numbering:"1.1",supplement:tr([Section],[Section]))
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:15pt)
    show heading:set par(justify:false,leading:lead)
    context if query(heading.where(outlined:true)).len()>0 {
      head(tr([Sommaire],[Summary contents]))
      show outline.entry:set block(above:0pt,below:5pt)
      outline(title:none,depth:1)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      head(tr([Table des figures],[List of figures]))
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
    show figure.where(kind:image):set figure(supplement:tr([Figure],[Figure]))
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
    if has("sources") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Sources primaires],[Primary sources]))
      s("sources")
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
    context if query(heading.where(outlined:true)).len()>0 {
      pagebreak(weak:true)
      head(tr([Table des matières],[Table of contents]))
      show outline.entry:set block(above:0pt,below:5pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:6)
    }
  }
}
