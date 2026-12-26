#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let fi=val("language")=="fi"
  let tr(f,e,l:fi)=if l {f}else{e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let degree(l:fi)=if val("degree")=="master" {tr([Opinnäytetyö, ylempi AMK],[Master's thesis],l:l)}else{tr([Opinnäytetyö, AMK],[Bachelor's thesis],l:l)}
  let school(l:fi)=tr([Jyväskylän ammattikorkeakoulu],[Jamk University of Applied Sciences],l:l)
  let navy=rgb("#171044")
  let work=("abstract","abstract-fi","abstract-en","declaration","glossary","body","bibliography","appendix").any(has)
  let main=("body","bibliography","appendix","glossary").any(has)
  show:oni-academic-defaults
  set document(title:if title in ("",none,[]) {degree()}else{title},author:names)
  set text(font:("Aptos",)+latin-sans,lang:if fi {"fi"}else{"en"},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:20.7pt,first-line-indent:0pt)
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  block(width:100%,height:100%,{
    // Decorative rule follows the school cover geometry; no official wordmark or logo is reproduced.
    place(top+left,rect(width:10mm,height:100%,fill:navy,stroke:none))
    block(width:100%,height:100%,inset:(left:23mm),{
      set par(justify:false,leading:3pt,spacing:0pt)
      text(size:19pt,weight:"bold",fill:navy,school())
      v(58mm)
      text(size:24pt,weight:"bold",title)
      if val("subtitle")!="" {v(18pt);text(size:16pt,weight:"bold",val("subtitle"))}
      if names.len()>0 {v(15pt);text(size:13pt,names.join(", "))}
      v(1fr)
      text(size:13pt,degree())
      if val("term")!="" {linebreak();val("term")}
      if val("programme")!="" {linebreak();val("programme")}
      v(27mm)
      text(size:12pt,weight:"bold",fill:navy,school())
    })
  })
  if work {
    pagebreak(weak:true)
    let abs(k,lf,primary:false)=if has(k) {
      set text(size:10.5pt,lang:if lf {"fi"}else{"en"})
      set par(justify:false,leading:3.2pt,spacing:12pt,first-line-indent:0pt)
      grid(columns:(65%,1fr),align:left+top,text(size:13pt,weight:"bold",fill:navy,school(l:lf)),text(weight:"bold",tr([Kuvailulehti],[Description],l:lf)))
      v(28pt)
      if names.len()>0 {strong(names.join(", "));parbreak()}
      let alternate=val("title_"+(if lf {"fi"}else{"en"}))
      let atitle=if primary or alternate=="" {title}else{alternate}
      strong(atitle)
      if primary and val("subtitle")!="" {linebreak();strong(val("subtitle"))}
      parbreak()
      let count=context {
        let end=query(<jamk-end>).first(default:none)
        if end!=none {[#(end.location().page()) #tr([sivua],[pages],l:lf)]}
      }
      [Jyväskylä: #school(l:lf)#if val("term")!="" {[, #val("term")]}#if main {[, #count]}.]
      parbreak()
      if val("programme")!="" {[#val("programme"). ]}
      degree(l:lf)
      parbreak()
      if val("permission") in ("yes","no") {
        [#tr([Julkaisulupa avoimessa verkossa],[Permission for open access publication],l:lf): #if val("permission")=="yes" {tr([Kyllä],[Yes],l:lf)}else{tr([Ei],[No],l:lf)}]
        parbreak()
      }
      [#tr([Julkaisun kieli],[Language of publication],l:lf): #if fi {tr([suomi],[Finnish],l:lf)}else{tr([englanti],[English],l:lf)}]
      parbreak()
      strong(tr([Tiivistelmä],[Abstract],l:lf))
      parbreak()
      s(k)
      let keys=if primary {meta.keywords}else{val("keys_"+(if lf {"fi"}else{"en"}))}
      if keys not in (none,"",[],[ ]) {
        parbreak()
        strong(tr([Avainsanat (asiasanat)],[Keywords/tags (subjects)],l:lf))
        parbreak()
        keys
      }
      if has("miscellaneous") and named {
        parbreak()
        strong(tr([Muut tiedot (salassa pidettävät liitteet)],[Miscellaneous (Confidential information)],l:lf))
        parbreak()
        s("miscellaneous")
      }
      pagebreak(weak:true)
    }
    if fi {
      if has("abstract"){abs("abstract",true,primary:true)}else{abs("abstract-fi",true,primary:true)}
      abs("abstract-en",false)
    }else{
      if has("abstract"){abs("abstract",false,primary:true)}else{abs("abstract-en",false,primary:true)}
      abs("abstract-fi",true)
    }
    if named and has("declaration") {
      set par(leading:8.7pt,spacing:20.7pt)
      strong(tr([VAKUUTUS],[DECLARATION]))
      v(18pt)
      s("declaration")
      v(22pt)
      grid(columns:(40mm,80mm),row-gutter:40pt,align:left,
        tr([Päiväys],[Date]),tr([Allekirjoitus],[Signature]),
        val("signature_date"),line(length:100%,stroke:.5pt))
      pagebreak(weak:true)
    }
    if main {
      let hdr=context {
        let start=query(<jamk-main-start>).first(default:none)
        if start!=none {align(right,str(here().page() - start.location().page() + 1))}
      }
      set page(paper:"a4",margin:20mm,numbering:"1",header:hdr,footer:none,header-ascent:50%)
      counter(page).update(1)
      [#metadata(none) <jamk-main-start>]
      set heading(numbering:"1.1",supplement:tr([Luku],[Chapter]))
      show heading:set text(size:12pt,weight:"bold")
      show heading.where(level:1):set text(size:16pt)
      show heading.where(level:2):set text(size:14pt)
      show heading:set block(width:100%,above:14.7pt,below:14.7pt,sticky:true)
      show heading.where(level:1):set block(above:20.7pt,below:26.7pt)
      show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
      let front(c)=block(width:100%,above:12pt,below:12pt,text(weight:"bold",c))
      context if query(heading.where(outlined:true)).len()>0 or has("appendix") {
        front(tr([Sisältö],[Contents]))
        show outline.entry:set text(size:12pt,weight:"regular")
        show outline.entry.where(level:1):set text(weight:"bold")
        show outline.entry:set block(above:0pt,below:8.7pt)
        outline(title:none,depth:3,indent:14pt)
        if has("appendix") {
          let starts=query(<jamk-app-start>)
          if starts.len()>0 {
            let start=starts.first().location().page()
            let hds=query(heading.where(level:1,outlined:false)).filter(h=>h.location().page()>=start)
            block(width:100%,above:6pt,below:8.7pt,text(weight:"bold",[#tr([Liitteet],[Appendices]) #box(width:1fr,repeat[.]) #counter(page).at(starts.first().location()).first()]))
            for (i,h) in hds.enumerate() {
              pad(left:14pt,block(width:100%,above:0pt,below:8.7pt,link(h.location(),[#tr([Liite],[Appendix]) #(i+1). #h.body #box(width:1fr,repeat[.]) #counter(page).at(h.location()).first()])))
            }
          }
        }
        if query(figure.where(kind:image,outlined:true)).len()>1 {
          front(tr([Kuviot],[Figures]))
          outline(title:none,target:figure.where(kind:image,outlined:true))
        }
        if query(figure.where(kind:table,outlined:true)).len()>1 {
          front(tr([Taulukot],[Tables]))
          outline(title:none,target:figure.where(kind:table,outlined:true))
        }
        pagebreak(weak:true)
      }
      if has("glossary") {
        front(tr([Lyhenteet],[Abbreviations]))
        s("glossary")
        pagebreak(weak:true)
      }
      set figure(numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Kuvio],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Taulukko],[Table]))
      set figure.caption(position:bottom,separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:12pt)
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
      show quote.where(block:true):set text(style:"italic")
      show quote.where(block:true):set par(leading:3.2pt,spacing:3.2pt)
      show quote.where(block:true):set block(inset:(left:10mm))
      if has("body"){s("body")}
      if has("bibliography") {
        pagebreak(weak:true)
        heading(level:1,numbering:none,tr([Lähteet],[References]))
        render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:24pt)
      }
      if has("appendix") {
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1 {[#tr([Liite],[Appendix]) #(n.first()).]}else{numbering("1.1",..n)}
        },outlined:false,supplement:tr([Liite],[Appendix]))
        show heading.where(level:1):h=>{
          context if counter(heading).get().first()>1 {pagebreak(weak:true)}
          [#metadata(none) <jamk-app-start>]
          h
        }
        set figure(outlined:false)
        s("appendix")
      }
    }
    [#metadata(none) <jamk-end>]
  }
}
