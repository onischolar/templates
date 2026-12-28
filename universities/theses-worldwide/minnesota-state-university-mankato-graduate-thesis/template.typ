#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"dissertation"}else{"thesis"}
  let font=if get("body_font",d:"arial")=="arial"{latin-sans}else{latin-serif}
  let sz=12pt
  let lead=sz*1.3
  let single=lead
  let abstract-lead=.15*sz
  let covers=false
  let committee=get("committee").split("\n").filter(n=>n!="")
  let sn=get("section_numbering",d:"yes")=="yes"
  let copyright=false
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=(left:1.5in,right:1in,top:1.5in,bottom:1in)
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<mnsu-body-start>).first(default:none)}else{query(<mnsu-front-start>).first(default:none)}
    let hide=fmt=="i" and get("abstract_number",d:"yes")=="no" and query(<mnsu-abstract-page>).any(x=>x.location().page()==here().page())
    if start!=none and not hide{align(right,text(size:sz,numbering(fmt,here().page()-start.location().page()+1)))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    v(30pt)
    meta.title
    if has(name){v(28pt);[By];linebreak();name}
    v(42pt)
    [A #kind submitted in partial fulfillment of the]
    linebreak()
    [requirements for the degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("program")){linebreak();[In];linebreak();get("program")}
    if has(get("concentration")){linebreak();get("concentration")}
    v(1fr)
    [Minnesota State University, Mankato]
    linebreak()
    [Mankato, Minnesota]
    if has(get("graduation")){linebreak();get("graduation")}
    v(50pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",header:foot("i"),header-ascent:36pt)
    counter(page).update(1)
    [#metadata(none) <mnsu-front-start>]
    v(18pt)
    {
      set par(first-line-indent:0pt,leading:abstract-lead,spacing:lead)
      if has(get("approval_date")){get("approval_date");parbreak()}
      meta.title
      parbreak()
      name
      v(28pt)
      [This #kind has been examined and approved by the following members of the student's committee.]
      let sign(n,role)=align(right,block(width:3.2in,above:30pt,below:6pt,{
        set par(first-line-indent:0pt,leading:abstract-lead,spacing:0pt)
        pdf.artifact(line(length:100%,stroke:.5pt))
        v(2pt)
        align(right,[#n #role])
      }))
      if has(get("chair")){sign(get("chair"),[Advisor])}
      for n in committee{sign(n,[Committee Member])}
    }
    pagebreak(weak:true)
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(weight:"bold",size:sz)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[Chapter #numbering("I",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:sz)
    },outlined:false)
    if has(at("abstract")){
      pagebreak(weak:true)
      [#metadata(none) <mnsu-abstract-page>]
      {
        set par(first-line-indent:0pt,leading:abstract-lead,spacing:7pt)
        align(center,{
          upper(meta.title)
          if has(name){parbreak();upper(name)}
          parbreak()
          upper([A #kind submitted in partial fulfillment of the requirements for the degree of])
          if has(get("degree_name")){linebreak();upper(get("degree_name"))}
          if has(get("program")){[ IN #upper(get("program"))]}
          v(6pt)
          [MINNESOTA STATE UNIVERSITY, MANKATO]
          linebreak()
          [MANKATO, MINNESOTA]
          if has(get("graduation")){linebreak();upper(get("graduation"))}
        })
        v(8pt)
        major([ABSTRACT],{
          set par(first-line-indent:(amount:.5in,all:true),leading:abstract-lead,spacing:abstract-lead)
          at("abstract")
        },newpage:false)
      }
    }
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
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
    pagebreak(weak:true)
    set page(numbering:"1",header:foot("1"))
    counter(page).update(1)
    [#metadata(none) <mnsu-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if sn{"I.1"}else{none})
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"I")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("I"): #upper(it.body)
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(style:"normal",weight:"bold")
    show heading.where(level:5):set text(style:"italic",weight:"regular")
    show heading.where(level:6):set text(style:"normal",weight:"regular")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",d:"top")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table or get("figure_caption",d:"top")=="top",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[#strong[#it.supplement #context it.counter.display(it.numbering)] #linebreak() #emph(it.body)])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if sn{"A.1"}else{none})
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>{
        let title=align(center,[APPENDIX #context counter(heading).display("A"): #upper(it.body)])
        if covers{align(center+horizon,title);pagebreak(weak:true)}
        else{block(width:100%,above:0pt,below:lead,sticky:true,title)}
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
