#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let sz=if get("font_size",d:"12")=="11"{11pt}else{12pt}
  let font=if get("font_family",d:"serif")=="sans"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let lead=sz*1.3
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
  set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let words=("ZERO","ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE")
  let word(n)=words.at(n,default:str(n))
  align(center+horizon,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    upper(meta.title)
    v(24pt)
    [A thesis presented to the faculty of the Graduate School of]
    linebreak()
    [Western Carolina University in partial fulfillment of the]
    linebreak()
    [requirements for the degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    v(18pt)
    [By]
    v(12pt)
    if has(name){name}
    v(24pt)
    if has(get("director")){[Director: #get("director")];linebreak()}
    for x in get("director_details").split("\n").filter(x=>x!=""){x;linebreak()}
    v(18pt)
    for (i,x) in get("committee").split("\n").filter(x=>x!="").enumerate(){
      if i==0{[Committee Members: #x]}else{x}
      linebreak()
    }
    if has(get("graduation")){v(18pt);get("graduation")}
    if has(name) and has(get("copyright_year")){v(36pt);[©#get("copyright_year") by #name]}
  })
  if has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")){
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:18pt-sz)
    counter(page).update(2)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:false,short:false)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:if short{single+2*(sz+single)}else{lead+sz+lead},sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(width:100%,above:if e.level==1{single+4pt}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #lower(word(counter(heading).at(e.element.location()).first())): ]}
        else{[]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },short:true)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          },short:true,outlined:true)
        }
      }
    }
    if has(at("symbols")){major([LIST OF ABBREVIATIONS],at("symbols"),outlined:true,short:true)}
    if has(at("abstract")){major([ABSTRACT],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      upper(meta.title)
      parbreak()
      if has(name){name;if has(get("degree_abbreviation")){[, #get("degree_abbreviation")]};parbreak()}
      if has(get("graduation")){[Western Carolina University (#get("graduation"))];parbreak()}
      if has(get("director")){[Director: #get("director")];parbreak()}
      at("abstract")
    },outlined:true)}
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot(),footer-descent:18pt-sz)
    counter(page).update(1)
    set heading(numbering:n=>[Chapter #lower(word(n))])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:sz,weight:"bold")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:single,spacing:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead+sz+lead,sticky:true,align(center,text(weight:"regular",[
      CHAPTER #context word(counter(heading).get().first()): #upper(it.body)
    ])))
    show heading.where(level:2):set align(center)
    show heading.where(level:4):it=>[#strong(it.body). ]
    show heading.where(level:5):it=>[#strong(emph(it.body)). ]
    show heading.where(level:6):it=>[#emph(it.body). ]
    // APA run-in levels are semantically preserved.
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
      for node in seq(oni-run-in-headings(at("body"),levels:(4,5,6))){if is-top(node){pagebreak(weak:true)};node}
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:entry-gap)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:entry-gap)
      },outlined:true)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A",supplement:[Appendix])
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"): #it.body
      ]))
      if not app.any(is-top){counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);heading(level:1,[Supplementary Material])}
      for node in app{if is-top(node){pagebreak(weak:true);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)};node}
    }
  }
}
