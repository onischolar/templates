#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"dissertation"}else{"thesis"}
  let font=if get("body_font",d:"arial")=="times"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
  let sz=int(get("body_size",d:"12"))*1pt
  let lead=1.3*sz
  let single=.15*sz
  let sn=get("section_numbers",d:"no")=="yes"
  let committee=get("committee").split("\n").filter(x=>x!="")
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let head(fmt)=context {
    let start=if fmt=="1"{query(<ualr-body-start>).first(default:none)}else{query(<ualr-front-start>).first(default:none)}
    if start!=none{align(right,text(size:11pt,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2})))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:font,size:12pt,lang:"en",hyphenate:false,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:false)
  align(left,{
    {
      set text(size:18pt,weight:"bold",top-edge:18pt)
      set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt)
      upper(meta.title)
    }
    if has(name){v(24pt);strong(upper(name))}
    if has(get("graduation")){linebreak();get("graduation")}
    v(16pt)
    [A #kind submitted to the Graduate School]
    linebreak()
    [University of Arkansas at Little Rock]
    v(16pt)
    [in partial fulfillment of the requirements for the degree of]
    if has(get("degree_name")){linebreak();strong(upper(get("degree_name")))}
    if has(get("program")){linebreak();[in #get("program")]}
    if has(get("academic_unit")){
      v(16pt)
      if get("academic_unit").starts-with("Department "){[in the #get("academic_unit")]}else{[in the Department of #get("academic_unit")]}
    }
    if has(get("academic_college")){
      linebreak()
      if get("academic_college").starts-with("College "){[in the #get("academic_college")]}else{[in the College of #get("academic_college")]}
    }
    if not meta.is_blind and (has(get("chair")) or has(get("cochair")) or committee.len()>0 or has(get("graduate_dean"))){
      v(14pt)
      pdf.artifact(line(length:100%,stroke:.6pt))
      v(10pt)
      strong[APPROVED BY]
      if has(get("chair")){v(10pt);strong[Committee Chair:];linebreak();get("chair")}
      if has(get("cochair")){parbreak();strong[Co-Chair:];linebreak();get("cochair")}
      if committee.len()>0{
        v(10pt)
        strong[Committee Members:]
        for n in committee{linebreak();n}
      }
      if has(get("graduate_dean")){v(10pt);strong[Graduate Dean:];linebreak();get("graduate_dean")}
    }
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",header:head("i"),header-ascent:27pt)
    counter(page).update(2)
    [#metadata(none) <ualr-front-start>]
    let year=if has(get("copyright_year")){get("copyright_year")}else{get("graduation").split(" ").last()}
    v(28pt)
    if has(year) and has(name){
      [© #year by #name]
      linebreak()
      [All rights reserved.]
    }
    v(44pt)
    text(size:14pt,weight:"bold")[Fair Use]
    v(16pt)
    [This #kind is protected by the copyright laws of the United States (Title 17 of the #emph[United States Code], revised in December 2022). Consistent with fair use as defined in Section 107 of Title 17, brief quotations from this material are allowed with proper acknowledgment. Use of this material for financial gain without the author's express written permission is not allowed.]
    v(44pt)
    text(size:14pt,weight:"bold")[Duplication]
    v(16pt)
    if get("duplication_permission",d:"blank")=="confirm"{
      [I authorize the Head of Interlibrary Loan or the Head of Archives at the Ottenheimer Library at the University of Arkansas at Little Rock to arrange for duplication of this #kind for educational or scholarly purposes when so requested by a library user. The duplication will be at the user's expense.]
    }
    let major(n,c,outlined:true,newpage:true,heading-size:16pt)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(size:heading-size,weight:"bold",top-edge:heading-size)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(left,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set text(size:sz,top-edge:sz)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")){major([Abstract],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      at("abstract")
    },outlined:false,heading-size:14pt)}
    if not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))){
      pagebreak(weak:true)
      if has(at("dedication")){major([Dedication],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        at("dedication")
      },outlined:false,newpage:false,heading-size:14pt)}
      if has(at("acknowledgements")){
        if has(at("dedication")){v(44pt)}
        major([Acknowledgements],{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          at("acknowledgements")
        },outlined:false,newpage:false,heading-size:14pt)
      }
    }
    if has(at("protocol")){major([Protocol or IRB Approval Statement],at("protocol"),outlined:false,heading-size:14pt)}
    major([Table of Contents],{
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:11pt)
    },outlined:false)
    for (k,n) in ((image,[List of Figures]),(table,[List of Tables])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")) or has(at("abbreviations")) or has(at("glossary")){
      major([List of Symbols, Abbreviations, and Nomenclature],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        set table(stroke:none,align:left+top,inset:(x:6pt,y:6.9pt))
        show table:set block(width:100%)
        for k in ("symbols","abbreviations","glossary"){if has(at(k)){at(k);parbreak()}}
      })
    }
    if has(at("preface")){major([Preface],at("preface"))}
    pagebreak(weak:true)
    set page(numbering:"1",header:head("1"))
    counter(page).update(1)
    [#metadata(none) <ualr-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if sn{"1.1"}else{none})
    show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"1")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(left,text(size:16pt,top-edge:16pt,[
      Chapter #context counter(heading).display("1"): #it.body
    ])))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(style:"normal",weight:"bold")
    show heading.where(level:5):set text(style:"italic",weight:"regular")
    show heading.where(level:6):set text(style:"normal",weight:"regular")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[
        #it.supplement #context it.counter.display(it.numbering). #it.body
      ])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("endnotes")){major([Endnotes],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      at("endnotes")
    })}
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if sn{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(left,text(size:16pt,top-edge:16pt,[
        Appendix #context counter(heading).display("A"): #it.body
      ])))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
