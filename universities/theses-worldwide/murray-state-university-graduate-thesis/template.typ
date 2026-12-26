#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sz=12pt
  let font=latin-serif
  let lead=if get("line_spacing",d:"double")=="single"{sz*.15}else if get("line_spacing")=="one-half"{sz*.725}else{sz*1.3}
  let single=sz*.15
  let entry-gap=if get("line_spacing")=="single"{sz*1.3}else{lead}
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let folio(n)=context align(right,counter(page).display(n))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let doc=if get("document_kind",d:"thesis")=="dissertation"{"Dissertation"}else{"Thesis"}
  align(center,{
    set par(leading:single,spacing:single)
    v(1.6in)
    upper(meta.title)
    v(1fr)
    [A #doc]
    linebreak()
    [Presented to]
    linebreak()
    if has(get("program")){[the Faculty of the Department (or School) of #get("program")];linebreak()}
    [Murray State University]
    linebreak()
    [Murray, Kentucky]
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();[of #get("degree_name")]}
    v(1fr)
    if has(name){[by #name];linebreak()}
    if has(get("graduation")){get("graduation")}
    v(2.4in)
  })
  if has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")){
    pagebreak(weak:true)
    set page(numbering:"i",header:folio("i"),header-ascent:36pt)
    counter(page).update(3)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgements],at("acknowledgements"))}
    if has(at("abstract-en")){
      major([Abstract],{
        set text(lang:"en")
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract-en")
        if meta.keywords_en_list.len()>0{parbreak();strong[Keywords: ];meta.keywords_en_list.join(", ")}
      })
    }
    if has(at("abstract")){
      major([Abstract],{
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();strong[Keywords: ];meta.keywords_list.join(", ")}
      })
    }
    if has(at("preface")){major([Preface],at("preface"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
      show outline.entry:e=>block(width:100%,above:if e.level==1{entry-gap+4pt}else{entry-gap},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("I",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #numbering("I",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    })
    for (k,n) in ((table,[List of Tables]),(image,[List of Illustrations])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([List of Symbols and Abbreviations],at("symbols"))}
    pagebreak(weak:true)
    set page(numbering:"1",header:context {let a=query(<murray-start>).first(default:none);if a!=none{align(right,numbering("1",here().page()-a.location().page()+1))}},header-ascent:36pt,footer:none)
    counter(page).update(1)
    [#metadata(none)<murray-start>]
    set heading(numbering:"I.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,{
      v(1in)
      align(center,[Chapter #context counter(heading).display("I"): #it.body]
    )})
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    set math.equation(numbering:"(1)")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){if is-top(node){pagebreak(weak:true)};node}
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"I.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("I"): #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{if is-top(node){pagebreak(weak:true)};node}
    }
    if has(at("bibliography")){
      major([Bibliography],{
        set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:entry-gap)
      },outlined:true)
    }
  }
}
