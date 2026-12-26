#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let lang=if val("language")=="nb" {"nb"}else{"en"}
  let tr(b,n,e,l:lang)=if l=="nb" {b}else{e}
  let named=not meta.is_blind and val("candidate")==""
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let degree=val("degree")
  let kind=if degree=="master" {tr([Masteroppgave],[],[Master’s thesis])}
    else if degree=="assignment" {tr([Semesteroppgave],[],[Written assignment])}
    else {tr([Bacheloroppgave],[],[Bachelor’s thesis])}
  let school=tr([Universitetet i Innlandet],[],[University of Inland Norway])
  let light=("Aptos",)+latin-sans
  let bodyfont=if val("font")=="calibri" {("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let body-size=if val("font")=="calibri" {11pt}else{12pt}
  let leading=body-size*.75
  let work=("abstract","abstract-nb","abstract-nn","abstract-en","acknowledgements","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:bodyfont,size:body-size,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:leading,spacing:12pt,first-line-indent:0pt)
  block(width:100%,height:100%,{
    set text(font:light)
    set par(justify:false,leading:4pt,spacing:0pt)
    grid(columns:(1fr,1fr),align:(left,right),
      text(size:14pt,fill:rgb("#24543c"),school),
      grid(columns:(1fr,1fr,1fr,1fr),gutter:0pt,
        rect(width:100%,height:9mm,fill:rgb("#edf4e8"),stroke:none),
        rect(width:100%,height:9mm,fill:rgb("#cddfcc"),stroke:none),
        rect(width:100%,height:9mm,fill:rgb("#e2f0df"),stroke:none),
        rect(width:100%,height:9mm,fill:rgb("#cddfcc"),stroke:none)))
    v(23mm)
    align(center,{
      if val("school")!="" {text(size:12pt,val("school"));v(5pt)}
      if not meta.is_blind and val("candidate")!="" {text(size:14pt,weight:"bold",val("candidate"))}
      else if names.len()>0 {text(size:14pt,weight:"bold",names.join(linebreak()))}
      v(1fr)
      text(size:22pt,weight:"bold",kind)
      v(9pt)
      text(size:24pt,weight:"bold",title)
      if lang=="nb" and val("title_en")!="" {v(6pt);text(size:20pt,val("title_en"))}
      if val("subtitle")!="" {v(4pt);text(size:20pt,val("subtitle"))}
      v(2fr)
      if val("programme")!="" {text(size:16pt,val("programme"));v(7pt)}
      if val("course_code")!="" {text(size:16pt,val("course_code"));v(7pt)}
      v(1fr)
      if val("year")!="" {text(size:18pt,weight:"bold",val("year"))}
    })
  })
  if work {
    pagebreak(weak:true)
    set page(numbering:"i",number-align:center+bottom,footer-descent:25%)
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:tr([Avsnitt],[Avsnitt],[Section]))
    show heading:set text(font:light,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:13pt)
    show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
    show heading:set par(justify:false,first-line-indent:0pt,leading:6pt)
    let front-title(t)=block(width:100%,above:0pt,below:12pt,text(font:light,size:16pt,weight:"bold",t))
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
    if lang!="en" {abs("abstract-en","en",val("keys_en"))}
    if lang!="nb" {abs("abstract-nb","nb",val("keys_nb"))}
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
        let r=query(<inn-ref>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:8pt,[#link(r.location(),tr([Referanser],[Referansar],[References]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      if has("appendix") {
        let r=query(<inn-app>).first(default:none)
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
    if has("body") {
      if degree!="assignment" {
        set figure(numbering:n=>[#counter(heading).get().first().#n])
        set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
        show heading.where(level:1):it=>{
          pagebreak(weak:true)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          it
        }
        s("body")
      }else{s("body")}
    }
    if has("bibliography") {
      pagebreak(weak:true)
      [#metadata(none) <inn-ref>]
      front-title(tr([Referanser],[Referansar],[References]))
      render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:12pt,hanging-indent:24pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      [#metadata(none) <inn-app>]
      front-title(tr([Vedlegg],[Vedlegg],[Appendices]))
      counter(heading).update(0)
      set figure(numbering:"1")
      set math.equation(numbering:"(1)")
      set heading(outlined:false,numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Vedlegg],[Vedlegg],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
      },supplement:tr([Vedlegg],[Vedlegg],[Appendix]))
      s("appendix")
    }
  }
}
