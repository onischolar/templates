#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"Dissertation"}else{"Thesis"}
  let roman=get("chapter_numbering",d:"arabic")=="roman"
  let sn=get("section_numbering",d:"no")=="yes"
  let chapter-fig=get("figure_numbering",d:"consecutive")=="chapter"
  let apnum=get("appendix_numbering",d:"letter")=="number"
  let lead=15.6pt
  let single=1.8pt
  let cover-gap=if meta.title.len()>180{55pt}else{72pt}
  let committee=get("committee").split("\n").filter(x=>x!="")
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let ch-number=n=>{let ch=counter(heading).get().first();if ch>0{[#ch.#n]}else{[#n]}}
  let ap-number=n=>{let ch=counter(heading).get().first();[#if apnum{[A#calc.max(1,ch)]}else{numbering("A",calc.max(1,ch))}.#n]}
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<astate-body-start>).first(default:none)}else{query(<astate-front-start>).first(default:none)}
    if start!=none{align(center,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2}))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  let margin=(left:1.25in,right:1.25in,top:1in,bottom:1in)
  set page(paper:"us-letter",margin:(left:1.25in,right:1.25in,top:2in,bottom:1in),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  grid(columns:100%,rows:(auto,1fr,auto),align:(x,y)=>if y==0{center+top}else if y==2{center+bottom}else{center+horizon},
    {
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        upper(meta.title)
      }
      if has(name){v(cover-gap);name}
      v(cover-gap)
      [A #kind presented to the faculty of Arkansas State University in partial fulfillment of the requirements for the Degree of]
      if has(get("degree_name")){v(single+12pt);upper(get("degree_name"))}
      v(48pt)
      [ARKANSAS STATE UNIVERSITY]
      if has(get("graduation")){linebreak();get("graduation")}
    },
    [],
    {
      if not meta.is_blind and (has(get("chair")) or committee.len()>0){
        [Approved by:]
        if has(get("chair")){linebreak();get("chair")}
        for n in committee{linebreak();n}
      }
    }
  )
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(margin:margin,numbering:"i",footer:foot("i"),footer-descent:21pt)
    counter(page).update(2)
    [#metadata(none) <astate-front-start>]
    if has(get("copyright_year")) and has(name){
      align(center+bottom,[
        © #get("copyright_year")
        #linebreak()
        #name
        #linebreak()
        ALL RIGHTS RESERVED
      ])
      pagebreak(weak:true)
    }
    let major(n,c,outlined:true,newpage:true,top2:false)={
      if newpage{pagebreak(weak:true)}
      if top2{v(1in)}
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")){
      major([ABSTRACT],{
        align(center,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          if has(name){name;parbreak()}
          upper(meta.title)
        })
        parbreak()
        at("abstract")
      },outlined:false,newpage:false,top2:true)
    }
    if has(at("dedication")) and not meta.is_blind{major([DEDICATION],at("dedication"),outlined:false,top2:true)}
    if has(at("acknowledgements")) and not meta.is_blind{major([ACKNOWLEDGEMENTS],at("acknowledgements"),outlined:false,top2:true)}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[APPENDIX #numbering(if apnum{"1"}else{"A"},counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[CHAPTER #numbering(if roman{"I"}else{"1"},counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#if e.level==1 and e.element.numbering!=none{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    },outlined:false,top2:true)
    for (k,n) in ((image,[LIST OF FIGURES]),(table,[LIST OF TABLES])){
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
    for (k,n) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS])){
      if has(at(k)){major(n,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        at(k)
      })}
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    [#metadata(none) <astate-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display(if chapter-fig{ch-number}else{"1"}) (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if sn{"1.1"}else{none})
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:if roman{"I"}else{"1"})
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display(if roman{"I"}else{"1"}): #upper(it.body)
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    show heading.where(level:4):set text(weight:"bold")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    set figure(numbering:if chapter-fig{ch-number}else{"1"},gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[
        #it.supplement #context it.counter.display(it.numbering). #it.body
      ])
    })
    set math.equation(numbering:if chapter-fig{n=>[(#ch-number(n))]}else{"(1)"})
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if is-top(node){
          pagebreak(weak:true)
          if chapter-fig{
            counter(figure.where(kind:table)).update(0)
            counter(figure.where(kind:image)).update(0)
            counter(math.equation).update(0)
          }
          v(1in)
        }
        node
      }
    }
    if has(at("endnotes")){major([NOTES],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      at("endnotes")
    })}
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if sn{if apnum{"1.1"}else{"A.1"}}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:if apnum{"1"}else{"A"})
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        APPENDIX #context counter(heading).display(if apnum{"1"}else{"A"}): #upper(it.body)
      ]))
      set figure(numbering:if chapter-fig{ap-number}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#ap-number(n))]}else{"(1)"})
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display(if chapter-fig{ap-number}else{"1"}) (Continued)]))
      })
      if not app.any(is-top){
        if chapter-fig{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        heading(level:1,[Supplementary Material])
      }
      for node in app{
        if is-top(node){
          pagebreak(weak:true)
          if chapter-fig{
            counter(figure.where(kind:table)).update(0)
            counter(figure.where(kind:image)).update(0)
            counter(math.equation).update(0)
          }
        }
        node
      }
    }
    if has(at("bibliography")){
      major(if get("bibliography_title",d:"references")=="bibliography"{[BIBLIOGRAPHY]}else if get("bibliography_title")=="works"{[WORKS CITED]}else{[REFERENCES]},{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
  }
}
