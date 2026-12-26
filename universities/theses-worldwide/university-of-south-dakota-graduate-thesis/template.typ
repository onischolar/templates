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
  let sz=int(get("body_size",d:"12"))*1pt
  let lead=sz
  let single=.15*sz
  let covers=false
  let loc=get("page_position",d:"center")
  let committee=get("committee").split("\n").filter(n=>n!="")
  let sn=get("section_numbering",d:"yes")=="yes"
  let copyright=doc and has(get("copyright_year")) and has(name)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=1in
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<usd-body-start>).first(default:none)}else{query(<usd-front-start>).first(default:none)}
    if start!=none{
      let n=text(size:sz,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{if copyright{3}else{2}}))
      if fmt=="1" and loc=="right"{align(right,n)}else{align(center,n)}
    }
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    v(58pt)
    strong(upper(meta.title))
    if has(name){v(32pt);[By];linebreak();name}
    for n in get("prior_degrees").split("\n").filter(n=>n!=""){linebreak();n}
    v(1fr)
    [A #if doc{[Dissertation]}else{[Thesis]} Submitted in Partial Fulfillment of]
    linebreak()
    [the Requirements for the Degree of #get("degree_name")]
    v(28pt)
    if has(get("academic_unit")){get("academic_unit");linebreak()}
    if has(get("program")){[#get("program") Program];linebreak()}
    [In the Graduate School]
    linebreak()
    [The University of South Dakota]
    if has(get("graduation")){linebreak();get("graduation")}
    v(28pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")) or copyright{
    pagebreak(weak:true)
    if copyright{
      align(center+horizon,[Copyright by #linebreak() #upper(name) #linebreak() #get("copyright_year") #linebreak() All Rights Reserved])
      pagebreak(weak:true)
    }
    set page(margin:(left:1in,right:1in,top:1in,bottom:1.35in),numbering:"i",footer:foot("i"),footer-descent:6pt)
    counter(page).update(if copyright{3}else{2})
    [#metadata(none) <usd-front-start>]
    let sign(n,role:"")=block(width:100%,above:22pt,below:8pt,align(center,{
      set par(first-line-indent:0pt,leading:single,spacing:0pt)
      pdf.artifact(line(length:3.8in,stroke:.5pt))
      v(2pt)
      [#role#n]
    }))
    align(center+horizon,{
      [The members of the Committee appointed to examine]
      linebreak()
      [the #kind of #name find it]
      linebreak()
      [satisfactory and recommend that it be accepted.]
      v(15pt)
      if has(get("chair")){sign(get("chair"),role:"Chairperson, ")}
      for n in committee{sign(n)}
    })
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
    if has(at("abstract")){
      major([ABSTRACT],{
        set par(first-line-indent:(amount:.15in,all:true),leading:single,spacing:single)
        at("abstract")
        if not meta.is_blind and (has(get("advisor")) or has(get("chair"))){
          v(34pt)
          align(right,grid(columns:(auto,3.2in),column-gutter:12pt,align:(left+top,center+top),
            [#if doc{[Dissertation]}else{[Thesis]} Advisor],
            block(width:100%,{
              set par(first-line-indent:0pt,leading:single,spacing:0pt)
              pdf.artifact(line(length:100%,stroke:.5pt))
              v(2pt)
              if has(get("advisor")){get("advisor")}else{get("chair")}
            })
          ))
        }
      })
    }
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
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF ILLUSTRATIONS])){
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
    set page(margin:if loc=="right"{(top:1.35in,bottom:1in,left:1in,right:1in)}else{(top:1in,bottom:1.35in,left:1in,right:1in)},numbering:"1",header:if loc=="right"{foot("1")}else{none},header-ascent:6pt,footer:if loc=="center"{foot("1")}else{none})
    counter(page).update(1)
    [#metadata(none) <usd-body-start>]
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
