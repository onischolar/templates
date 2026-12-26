#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"Dissertation"}else{"Thesis"}
  let portfolio=get("structure",d:"standard")=="portfolio"
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let lead=15.6pt
  let single=1.8pt
  let margin=(left:if get("print_binding",d:"digital")=="bound"{1.5in}else{1in},right:1in,top:1in,bottom:1in)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let committee=get("committee").split("\n").filter(x=>x!="")
  let short-title=if has(get("short_title")){get("short_title")}else{
    let out=""
    for word in meta.title.split(" "){
      let next=if out==""{word}else{out+" "+word}
      if next.len()>50 and out!=""{break}
      out=next
    }
    out
  }
  let page-from-start(fmt)=context {
    let start=query(<uttyler-front-start>).first(default:none)
    if start!=none{numbering(fmt,here().page()-start.location().page()+1)}
  }
  let tophead(fmt)=context {
    set par(first-line-indent:0pt,leading:single)
    if not portfolio{grid(columns:(1fr,auto),align:(left,right),upper(short-title),page-from-start(fmt))}
  }
  let bottomhead(fmt)=context align(center,page-from-start(fmt))
  let sign(n,role)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(24pt)
    pdf.artifact(line(length:100%,stroke:.6pt))
    linebreak()
    align(right,[#role#if has(n){[: #n]}])
  })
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
  align(center+horizon,{
    upper(meta.title)
    v(32pt)
    [by]
    if has(name){v(32pt);upper(name)}
    v(55pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [A #lower(kind) submitted in partial fulfillment]
      linebreak()
      [of the requirements for the degree of]
      if has(get("degree_name")){linebreak();get("degree_name")}
      if has(get("program")){linebreak();get("program")}
      if has(get("chair")){parbreak();[#get("chair"), Committee Chair]}
      if has(get("academic_college")){linebreak();get("academic_college")}
    }
    v(70pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [The University of Texas at Tyler]
      if has(get("graduation")){linebreak();get("graduation")}
    }
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    align(center+horizon,{
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        [The University of Texas at Tyler]
        linebreak()
        [Tyler, Texas]
        v(18pt)
        [This is to certify that the #if doc{[Doctoral Dissertation]}else{[Master's Thesis]} of]
        if has(name){v(14pt);upper(name)}
        v(14pt)
        [has been approved for the #lower(kind) requirement on]
        if has(get("defense_date")){linebreak();get("defense_date")}
        if has(get("degree_name")){linebreak();[for the #get("degree_name") degree]}
      }
      v(20pt)
      align(right,block(width:3.7in,{
        align(right,[Approvals:])
        sign(get("chair"),[#kind Chair])
        for n in committee{sign(n,[Member])}
        sign(get("department_chair"),[Chair#if has(get("program")){[, #get("program")]}])
        sign(get("college_dean"),[Dean#if has(get("academic_college")){[, #get("academic_college")]}])
      }))
    })
    if has(get("copyright_year")) and has(name){
      pagebreak(weak:true)
      align(center+horizon,[
        © Copyright by #name #get("copyright_year")
        #linebreak()
        All rights reserved
      ])
    }
    if has(at("acknowledgements")) and not meta.is_blind{
      pagebreak(weak:true)
      v(1in)
      align(center,[Acknowledgments])
      parbreak()
      {
        set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
        at("acknowledgements")
      }
    }
    pagebreak(weak:true)
    let frontfmt=if portfolio{"i"}else{"1"}
    set page(numbering:frontfmt,header:if portfolio{none}else{tophead(frontfmt)},footer:if portfolio{bottomhead(frontfmt)}else{none},header-ascent:27pt,footer-descent:21pt)
    counter(page).update(1)
    [#metadata(none) <uttyler-front-start>]
    let major(n,c,outlined:true,newpage:true,bolded:false)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(size:12pt,weight:if bolded{"bold"}else{"regular"})
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    major(if portfolio{[Table of Contents]}else{[TABLE OF CONTENTS]},{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if not portfolio{grid(columns:(1fr,auto),[Chapter],[Page])}
      show outline.entry:e=>block(above:if e.level==1{10pt}else{0pt},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()). ]}
        else if e.level==1{if portfolio{[Chapter #counter(heading).at(e.element.location()).first(): ]}else{[#counter(heading).at(e.element.location()).first() ]}}
        else{[]},
        [#if e.level==1 and e.element.supplement==[Chapter] and not portfolio{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    },outlined:false,newpage:false)
    for (k,n,label) in ((table,if portfolio{[List of Tables]}else{[LIST OF TABLES]},[Table]),(image,if portfolio{[List of Figures]}else{[LIST OF FIGURES]},[Figure])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            if not portfolio{grid(columns:(1fr,auto),label,[Page])}
            show outline.entry:e=>block(above:single,below:0pt,link(e.element.location(),e.indented(
              [#e.element.counter.at(e.element.location()).first() ],
              [#if k==image{trim-caption(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("abstract")){major([Abstract],{
      align(center,{
        strong(upper(meta.title))
        v(lead)
        if has(name){name;linebreak()}
        if has(get("chair")){[#kind Chair: #get("chair")];linebreak()}
        [The University of Texas at Tyler]
        if has(get("graduation")){linebreak();get("graduation")}
      })
      parbreak()
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        at("abstract")
        if has(get("keywords")){parbreak();emph[Keywords: ]+get("keywords")}
      }
    },bolded:true)}
    pagebreak(weak:true)
    if portfolio{
      counter(page).update(1)
    }
    set page(numbering:"1",header:if portfolio{none}else{tophead("1")},footer:if portfolio{context{
      let start=query(<uttyler-body-start>).first(default:none)
      if start!=none{align(center,str(here().page()-start.location().page()+1))}
    }}else{none},footer-descent:21pt)
    [#metadata(none) <uttyler-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:none)
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"1")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      Chapter #context counter(heading).display("1")#if portfolio{[: #it.body]}else{linebreak();it.body}
    ]))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong(it.body)))
    show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong(emph(it.body))))
    show heading.where(level:4):it=>strong[#it.body. ]
    show heading.where(level:5):it=>strong(emph[#it.body. ])
    show heading.where(level:6):it=>emph[#it.body. ]
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:true,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[
        #strong[#it.supplement #context it.counter.display(it.numbering)]
        #linebreak()
        #emph(it.body)
      ])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:12pt)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(4,5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      },bolded:true)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set page(header:context {
        let current=here().page()
        let sections=query(heading.where(supplement:[Appendix],level:1))
        let section=sections.filter(h=>h.location().page()<=current).last(default:none)
        block(width:100%,height:12pt,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          if not portfolio{tophead("1")}
          if section!=none and current>section.location().page(){
            place(center+top,dy:if portfolio{0pt}else{18pt},strong[Appendix #numbering("A",counter(heading).at(section.location()).first()) (Continued)])
          }
        })
      },header-ascent:27pt)
      set heading(numbering:none,supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
        Appendix #context counter(heading).display("A")
        #linebreak()
        #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in seq(oni-run-in-headings(at("appendix"),levels:(4,5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("vita")) and not meta.is_blind{major(if portfolio{[Biographical Sketch]}else{[Biosketch]},at("vita"),bolded:true)}
  }
}
