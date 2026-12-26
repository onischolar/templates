#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let lang=if val("language") in ("nb","nn") {val("language")}else{"en"}
  let tr(b,n,e,l:lang)=if l=="nb" {b}else if l=="nn" {n}else{e}
  let named=not meta.is_blind and val("candidate")==""
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let master=val("degree")=="master"
  let kind=if master {tr([MASTEROPPGAVE],[MASTEROPPGÅVE],[MASTER’S THESIS])}
    else {tr([BACHELOROPPGAVE],[BACHELOROPPGÅVE],[BACHELOR’S THESIS])}
  let school=tr([Høgskulen på Vestlandet],[Høgskulen på Vestlandet],[Western Norway University of Applied Sciences])
  let dark=rgb("#002c3d")
  let teal=rgb("#008ca9")
  let light=("Calibri Light",)+latin-sans
  let bodyfont=if val("font")=="times" {("Times New Roman",)+latin-serif}
    else if val("font")=="arial" {("Arial",)+latin-sans}
    else {("Calibri",)+latin-sans}
  let work=("abstract","abstract-nb","abstract-nn","abstract-en","acknowledgements","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:bodyfont,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:9.9pt,spacing:12pt,first-line-indent:0pt)
  block(width:100%,height:100%,{
    set text(font:light)
    set par(justify:false,leading:3pt,spacing:0pt)
    place(top+left,move(dx:-25mm,dy:-25mm,rect(width:210mm,height:68mm,fill:dark,stroke:none)))
    place(top+right,move(dx:25mm,dy:-25mm,polygon((0pt,35mm),(20mm,0pt),(34mm,0pt),(34mm,44mm),(19mm,68mm),fill:rgb("#00a7bf"),stroke:none)))
    place(top+left,move(dy:-8mm,block(width:105mm,text(size:18pt,weight:"bold",fill:white,school))))
    v(54mm)
    text(size:36pt,weight:"bold",fill:dark,kind)
    v(8pt)
    text(size:28pt,title)
    if lang!="en" and val("title_en")!="" {v(5pt);text(size:28pt,val("title_en"))}
    if val("subtitle")!="" {v(3pt);text(size:18pt,val("subtitle"))}
    v(1fr)
    if not meta.is_blind and val("candidate")!="" {
      text(size:26pt,weight:"bold",fill:teal,[#tr([Kandidatnummer],[Kandidatnummer],[Candidate number]): #val("candidate")])
    }else if names.len()>0 {
      text(size:26pt,weight:"bold",fill:teal,names.join(linebreak()))
    }
    v(1fr)
    set text(size:20pt,fill:teal)
    for k in ("programme","school","supervisor","term") {
      if val(k)!="" and (k!="supervisor" or named) {block(width:100%,above:0pt,below:4pt,val(k))}
    }
  })
  if work {
    pagebreak(weak:true)
    if val("originality")=="confirmed" and not meta.is_blind {
      v(25mm)
      text(size:10pt,tr(
        [Jeg bekrefter at arbeidet er selvstendig utarbeidet, og at referanser til alle kilder som er brukt i arbeidet er oppgitt, jf. forskrift om studium og eksamen ved Høgskulen på Vestlandet, § 12-1.],
        [Eg stadfestar at arbeidet er sjølvstendig utarbeidd, og at kjeldetilvisingar til alle kjelder som er brukte i arbeidet er oppgitt, jf. forskrift om studium og eksamen ved Høgskulen på Vestlandet, § 12-1.],
        [I confirm that the work is self-prepared and that references to all sources used in the work are provided, cf. the Regulation relating to academic studies and examinations at Western Norway University of Applied Sciences, § 12-1.]))
      pagebreak(weak:true)
    }
    set heading(numbering:none,supplement:tr([Avsnitt],[Avsnitt],[Section]))
    show heading:set text(font:light,size:12pt,style:"italic",fill:teal)
    show heading.where(level:1):set text(size:20pt,style:"normal")
    show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold",fill:dark)
    show heading.where(level:3):set text(size:12pt,fill:black)
    show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
    show heading:set par(justify:false,first-line-indent:0pt,leading:6pt)
    let front-title(t)=block(width:100%,above:0pt,below:12pt,text(font:light,size:20pt,fill:teal,t))
    let abs(k,l,keys)=if has(k) {
      set text(lang:l)
      front-title(tr([Sammendrag],[Samandrag],[Abstract],l:l))
      s(k)
      if keys not in (none,"",[],[ ]) {v(8pt);[#strong(tr([Nøkkelord:],[Nøkkelord:],[Keywords:],l:l)) #keys]}
      pagebreak(weak:true)
    }
    if has("abstract"){abs("abstract",lang,meta.keywords)}
    else if lang=="en"{abs("abstract-en","en",val("keys_en"))}
    else if lang=="nb"{abs("abstract-nb","nb",val("keys_nb"))}
    else{abs("abstract-nn","nn",val("keys_nn"))}
    if lang!="en" {abs("abstract-en","en",val("keys_en"))}
    if lang!="nb" {abs("abstract-nb","nb",val("keys_nb"))}
    if lang!="nn" {abs("abstract-nn","nn",val("keys_nn"))}
    if has("acknowledgements") and named {
      front-title(tr([Forord],[Føreord],[Acknowledgements]))
      s("acknowledgements")
      pagebreak(weak:true)
    }
    context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {
      front-title(tr([Innholdsfortegnelse],[Innhaldsliste],[Table of Contents]))
      show outline.entry:set text(size:12pt,weight:"regular")
      show outline.entry:set block(above:0pt,below:8pt)
      outline(title:none,depth:3,indent:12pt)
      if has("bibliography") {
        let r=query(<hvl-ref>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:8pt,[#link(r.location(),tr([Referanser],[Referansar],[References]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      if has("appendix") {
        let r=query(<hvl-app>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:8pt,[#link(r.location(),tr([Vedlegg],[Vedlegg],[Appendices]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image)).len()>0 {
      front-title(tr([Figurliste],[Figurliste],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table)).len()>0 {
      front-title(tr([Tabelliste],[Tabelliste],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom,footer-descent:25%)
    counter(page).update(1)
    set figure(numbering:"1",gap:6pt)
    set table(align:left+top)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Tabell],[Table]))
    set figure.caption(position:bottom,separator:[. ])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,leading:3pt,spacing:0pt)
    show:oni-figures.with(layout:p=>{
      if p.above {p.words;p.captions;v(6pt);p.body}
      else {p.body;v(4pt);p.captions}
      if p.note!=none {p.note}
      p.footnotes
    })
    set math.equation(numbering:"(1)")
    if has("body") {s("body")}
    if has("bibliography") {
      pagebreak(weak:true)
      [#metadata(none) <hvl-ref>]
      front-title(tr([Referanser],[Referansar],[References]))
      render-bib(s("bibliography"),size:12pt,leading:9.9pt,entry-spacing:12pt,hanging-indent:24pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      [#metadata(none) <hvl-app>]
      front-title(tr([Vedlegg],[Vedlegg],[Appendices]))
      counter(heading).update(0)
      set heading(outlined:false,numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Vedlegg],[Vedlegg],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
      },supplement:tr([Vedlegg],[Vedlegg],[Appendix]))
      s("appendix")
    }
  }
}
