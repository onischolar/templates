#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")
  let kind=if doc=="dissertation"{"dissertation"}else if doc=="dnp"{"DNP project"}else{"thesis"}
  let kind-label=if doc=="dissertation"{"dissertation"}else if doc=="dnp"{"DNP project"}else{"thesis"}
  let bound=get("print_binding",d:"digital")=="bound"
  let margin=(left:if bound{1.5in}else{1in},right:1in,top:1in,bottom:1in)
  let lead=15.6pt
  let single=1.8pt
  let justify=get("justify",d:"ragged")=="justify"
  let hs=get("heading_style",d:"decimal")
  let committee=get("committee").split("\n").filter(x=>x!="")
  let joint=get("joint_universities").split("\n").filter(x=>x!="")
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let ch-number=n=>{let ch=counter(heading).get().first();if ch>0{[#ch.#n]}else{[#n]}}
  let ap-number=n=>{let ch=counter(heading).get().first();[#numbering("A",calc.max(1,ch)).#n]}
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<uah-body-start>).first(default:none)}else{query(<uah-front-start>).first(default:none)}
    if start!=none{align(center,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2}))}
  }
  let university={
    [The University of Alabama in Huntsville]
    for u in joint{linebreak();u}
  }
  let trim-caption(c)={
    let out=[]
    for node in seq(c){
      if node.has("text"){
        let parts=node.text.split(".")
        out+=text(parts.first())
        if parts.len()>1{break}
      }else{out+=node}
    }
    out
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margin,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  grid(columns:100%,rows:(auto,1fr,auto),align:(x,y)=>if y==0{center+top}else if y==2{left+bottom}else{center+horizon},
    strong({
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        upper(meta.title)
      }
      if has(name){v(27.6pt);name}
      parbreak()
      [A #upper(kind)]
      parbreak()
      [Submitted in partial fulfillment of the requirements]
      linebreak()
      [for the degree of #get("degree_name")]
      if has(get("program")){linebreak();[in];linebreak();get("program")}
      linebreak()
      [to]
      linebreak()
      if joint.len()>0{[The Graduate Schools]}else{[The Graduate School]}
      linebreak()
      [of]
      linebreak()
      university
      if has(get("graduation")){linebreak();get("graduation")}
    }),
    [],
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if not meta.is_blind and (has(get("advisor")) or has(get("chair")) or committee.len()>0 or has(get("department_chair")) or has(get("college_dean")) or has(get("graduate_dean"))){
        strong[Approved by:]
        if has(get("advisor")){linebreak();[#get("advisor"), Research Advisor]}
        if has(get("chair")) and get("chair")!=get("advisor"){linebreak();[#get("chair"), Committee Chair]}
        for n in committee{linebreak();[#n, Committee Member]}
        for (k,r) in (("department_chair","Department Chair"),("college_dean","College Dean"),("graduate_dean","Graduate Dean")){
          if has(get(k)){linebreak();[#get(k), #r]}
        }
      }
    }
  )
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",footer:foot("i"),footer-descent:21pt)
    counter(page).update(2)
    [#metadata(none) <uah-front-start>]
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(size:12pt,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justify)
    if has(at("abstract")){
      major([Abstract],{
        align(center,strong({
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          upper(meta.title)
          if has(name){parbreak();name}
          parbreak()
          [A #kind-label submitted in partial fulfillment of the requirements]
          linebreak()
          [for the degree of #get("degree_name")]
          if has(get("program")){linebreak();get("program")}
          linebreak()
          university
          if has(get("graduation")){linebreak();get("graduation")}
        }))
        parbreak()
        pad(left:if bound{0pt}else{.5in},{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          h(.5in)
          at("abstract")
        })
      },newpage:false)
    }
    major([Artificial Intelligence Statement],{
      if has(get("ai_statement")){align(left,get("ai_statement"))}
      if get("copyright",d:"no")=="yes" and has(name){
        v(1fr)
        align(center,{
          [©]
          linebreak()
          name
          linebreak()
          [All Rights Reserved]
        })
      }
    },newpage:has(at("abstract")))
    if has(at("acknowledgements")) and not meta.is_blind{major([Acknowledgements],at("acknowledgements"))}
    if has(at("dedication")) and not meta.is_blind{major([Dedication],at("dedication"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()). ]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(). ]}
        else{[#e.prefix()]},
        [#if e.level==1{strong(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    })
    for (k,n) in ((image,[List of Figures]),(table,[List of Tables])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#trim-caption(e.body()) #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    for (key,label) in (("symbols",[List of Symbols]),("schemas",[List of Schemas]),("equations",[List of Equations]),("abbreviations",[List of Abbreviations]),("glossary",[Glossary])){
      if has(at(key)){major(label,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        if key in ("symbols","abbreviations","glossary"){
          set table(stroke:none,align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:6pt,y:6.9pt))
          show table:set block(width:100%)
          at(key)
        }else{at(key)}
      })}
    }
    if has(at("epigraph")){
      pagebreak(weak:true)
      {
        show heading.where(level:1):it=>[]
        heading(level:1,numbering:none,[Epigraph])
      }
      align(center+horizon,emph(at("epigraph")))
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    [#metadata(none) <uah-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(center,text(size:10pt,[Table #counter(figure.where(kind:table)).display(ch-number) (Continued)])))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justify)
    set heading(numbering:if hs=="plain"{none}else if hs=="alpha"{"A.1.a.i"}else{"1.1"})
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+single,below:lead+single,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"1")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      Chapter #context counter(heading).display("1"). #it.body
    ]))
    let subhead(it,level)=block(width:100%,above:lead+single,below:lead+single,sticky:true,pad(left:if hs=="alpha"{(level - 2)*.5in}else{0pt},align(left,[
      #if it.numbering!=none{context counter(heading).display(it.numbering);[ ]}#it.body
    ])))
    show heading.where(level:2):it=>subhead(it,2)
    show heading.where(level:3):it=>subhead(it,3)
    show heading.where(level:4):it=>subhead(it,4)
    show heading.where(level:5):it=>subhead(it,5)
    show heading.where(level:6):it=>subhead(it,6)
    set figure(numbering:ch-number,gap:6pt)
    show figure:set block(above:lead+single,below:lead+single)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      align(center,[
        #strong[#it.supplement #context it.counter.display(it.numbering)] #it.body#if not seq(it.body).last(default:[]).fields().at("text",default:"").ends-with("."){[.]}
      ])
    })
    set math.equation(numbering:n=>[(#ch-number(n))])
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if is-top(node){
          pagebreak(weak:true)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          v(1in)
        }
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
    if has(at("bibliography_additional")){major([Bibliography],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      at("bibliography_additional")
    })}
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A"). #it.body
      ]))
      set figure(numbering:ap-number)
      set math.equation(numbering:n=>[(#ap-number(n))])
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(center,text(size:10pt,[Table #counter(figure.where(kind:table)).display(ap-number) (Continued)])))
      })
      if not app.any(is-top){
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        heading(level:1,[Supplementary Material])
      }
      for node in app{
        if is-top(node){
          pagebreak(weak:true)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        node
      }
    }
  }
}
