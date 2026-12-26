#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let sv=val("language")=="sv"
  let tr(a,b,l:sv)=if l {a}else{b}
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}
  let title=meta.at("title",default:"")
  let degree=val("degree")
  let kind=if degree=="project" {tr([Examensarbete],[Degree project])}
    else if degree=="master-one" {tr([Magisteruppsats],[Master's thesis])}
    else if degree=="master" {tr([Masteruppsats],[Master's thesis])}
    else {tr([Kandidatuppsats],[Bachelor's thesis])}
  let school=tr([Högskolan i Halmstad],[Halmstad University])
  let cover=val("cover_mode")!="body-only"
  let sans=("Gill Sans Std",)+latin-sans
  let garamond=("Adobe Garamond Pro",)+latin-serif
  let work=("abstract","abstract-en","abstract-sv","acknowledgements","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:(x:if sv {30mm}else{40mm},y:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if sv {"sv"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:3.8pt,spacing:8pt,first-line-indent:0pt)
  if cover {
    set page(margin:(x:25mm,y:25mm))
    block(width:100%,height:100%,{
      set text(font:sans)
      set par(leading:4pt,spacing:0pt)
      place(top+right,move(dx:25mm,dy:-25mm,polygon((0pt,0pt),(145mm,0pt),(145mm,35mm),fill:rgb("#009bd9"),stroke:none)))
      place(top+right,move(dx:25mm,dy:-25mm,polygon((65mm,0pt),(125mm,0pt),(125mm,19mm),fill:rgb("#0052a5"),stroke:none)))
      v(23mm)
      text(font:garamond,size:36pt,weight:"bold",fill:rgb("#28689b"),kind)
      if val("programme")!="" {linebreak();text(size:24pt,val("programme"))}
      let core=block(width:100%,{
        text(size:28pt,title)
        if val("subtitle")!="" {v(6pt);text(size:18pt,val("subtitle"))}
      })
      context {
        let tall=measure(core,width:160mm).height
        v(calc.max(12pt,calc.min(65mm,105mm-tall)))
        core
      }
      v(1fr)
      if val("major")!="" {text(size:18pt,val("major"));v(4pt)}
      text(font:garamond,size:14pt,[#val("city") #val("term")])
      if names.len()>0 {v(5pt);text(font:garamond,size:14pt,names.join(linebreak()))}
      v(9mm)
      align(right,text(size:14pt,fill:rgb("#28689b"),school))
    })
    if work {pagebreak(weak:true)}
    set page(margin:(x:if sv {30mm}else{40mm},y:25mm))
  }
  if work {
    if not cover {counter(page).update(2)}
    set heading(numbering:none,supplement:tr([Avsnitt],[Section]))
    show heading:set text(font:sans,size:10pt,weight:"regular")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:12pt)
    show heading:set block(above:10pt,below:7pt,width:100%,sticky:true)
    show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
    let front(k,l,key,keys)=if has(k) {
      block(width:100%,above:0pt,below:11pt,text(font:sans,size:18pt,weight:"regular",l))
      s(k)
      if keys not in (none,"",[],[ ]) {v(8pt);[#strong(key) #keys]}
      pagebreak(weak:true)
    }
    if sv {
      if has("abstract"){front("abstract",[Sammanfattning],[Nyckelord:],meta.keywords)}
      else {front("abstract-sv",[Sammanfattning],[Nyckelord:],val("keys_sv"))}
      front("abstract-en",[Abstract],[Keywords:],val("keys_en"))
    }else{
      front("abstract-sv",[Summary],[Keyword:],val("keys_sv"))
      if has("abstract"){front("abstract",[Abstract],[Keywords:],meta.keywords)}
      else {front("abstract-en",[Abstract],[Keywords:],val("keys_en"))}
    }
    front("acknowledgements",tr([Förord],[Preface]),[],none)
    context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {
      block(width:100%,above:0pt,below:13pt,text(font:sans,size:18pt,weight:"regular",tr([Innehållsförteckning],[Table of contents])))
      show outline.entry:set text(size:12pt,weight:"regular")
      show outline.entry:set block(above:0pt,below:2pt)
      outline(title:none,depth:3,indent:12pt)
      if has("bibliography") {
        let r=query(<hh-ref>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:2pt,[#link(r.location(),tr([Referenser],[References]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      if has("appendix") {
        let r=query(<hh-app>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:2pt,[#link(r.location(),tr([Bilagor],[Appendices]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom,footer-descent:25%)
    set figure(numbering:"1",gap:6pt)
    set table(align:left+top)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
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
      [#metadata(none) <hh-ref>]
      block(width:100%,above:0pt,below:10pt,text(font:sans,size:18pt,weight:"regular",tr([Referenser],[References])))
      render-bib(s("bibliography"),size:12pt,leading:3.8pt,entry-spacing:8pt,hanging-indent:24pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      [#metadata(none) <hh-app>]
      block(width:100%,above:0pt,below:10pt,text(font:sans,size:18pt,weight:"regular",tr([Bilagor],[Appendices])))
      set heading(outlined:false,numbering:none,supplement:tr([Bilaga],[Appendix]))
      s("appendix")
    }
  }
}
