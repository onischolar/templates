#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sz=if get("font_size",d:"12")=="10"{10pt}else if get("font_size")=="11"{11pt}else{12pt}
  let font=if get("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let lead=if get("line_spacing",d:"double")=="single"{sz*.15}else if get("line_spacing")=="one-half"{sz*.725}else{sz*1.3}
  let single=sz*.15
  let entry-gap=if get("line_spacing")=="single"{sz*1.3}else{lead}
  let margins=(left:1in,right:1in,top:1in,bottom:1in)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let foot()=context align(center,counter(page).display("1"))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  let doc=if get("document_kind",d:"thesis")=="dissertation"{"Dissertation"}else if get("document_kind")=="dnp"{"DNP Project"}else{"Thesis"}
  align(center,{
    meta.title
    v(1fr)
    [A #doc]
    linebreak()
    [Presented to the Faculty]
    linebreak()
    if has(get("department")){[of the Department of #get("department")];linebreak()}
    [West Chester University]
    linebreak()
    [West Chester, Pennsylvania]
    v(24pt)
    [In Partial Fulfillment of the Requirements for the Degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    v(1fr)
    if has(name){name;linebreak()}
    if has(get("graduation")){get("graduation")}
    if has(get("copyright_year")) and has(name){parbreak();[© #get("copyright_year") #name]}
  })
  if has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")){
    set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
    let major(n,c,outlined:false)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:15.6pt,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgements],at("acknowledgements"))}
    if has(at("abstract-en")){
      major([Abstract],{
        set text(lang:"en")
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract-en")
        if meta.keywords_en_list.len()>0{parbreak();[Keywords: ];meta.keywords_en_list.join(", ")}
      })
    }
    if has(at("abstract")){
      major([Abstract],{
        set par(first-line-indent:0pt,leading:sz*1.3,spacing:sz*1.3)
        at("abstract")
        if meta.keywords_list.len()>0{parbreak();[Keywords: ];meta.keywords_list.join(", ")}
      })
    }
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
      show outline.entry:e=>block(width:100%,above:if e.level==1{entry-gap+4pt}else{entry-gap},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    })
    for (k,n) in ((table,[List of Tables]),(image,[List of Figures])){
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
    set page(numbering:"1",footer:foot(),footer-descent:18pt-sz)
    counter(page).update(1)
    set text(size:sz,top-edge:sz,bottom-edge:0pt)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      Chapter #context counter(heading).display("1"): #it.body
    ]))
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
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:entry-gap)
      },outlined:true)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{if is-top(node){pagebreak(weak:true)};node}
    }
  }
}
