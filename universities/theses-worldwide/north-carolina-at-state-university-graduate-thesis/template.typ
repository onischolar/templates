#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let mode=get("document_kind",d:"thesis")
  let type-name=if mode=="thesis"{"thesis"}else if mode=="project"{"doctoral project"}else{"dissertation"}
  let type-full=if mode=="thesis"{"Master’s Thesis"}else if mode=="project"{"Doctoral Project"}else{"Doctoral Dissertation"}
  let numbered=get("heading_numbers",d:"yes")=="yes"
  let chapter-fig=get("figure_numbers")=="chapter"
  let justify=get("paragraph_alignment")=="justified"
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("abbreviations"))
    or has(at("symbols"))
    or (not meta.is_blind and (has(at("vita")) or has(at("dedication")) or has(at("acknowledgements"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=app-nodes.filter(is-top).len()
  let committee=get("committee").split("\n").filter(x=>x!="")
  let sign(n,role)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(26pt)
    pdf.artifact(line(length:100%,stroke:.6pt))
    linebreak()
    if has(n){n;linebreak()}
    role
  })
  let folio(fmt)=context align(right,counter(page).display(fmt))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  align(center,{
    meta.title
    if has(name){parbreak();name}
    parbreak()
    [North Carolina A&T State University]
    v(100pt)
    [A #type-name submitted to the graduate faculty]
    linebreak()
    [in partial fulfillment of the requirements for the degree of]
    if has(get("degree_name")){linebreak();upper(get("degree_name"))}
    if has(get("department")){linebreak();[Department: #get("department")]}
    if has(get("major")){linebreak();[Major: #get("major")]}
    if not meta.is_blind and has(get("advisor")){linebreak();[Major Professor: #get("advisor")]}
    linebreak()
    [Greensboro, North Carolina]
    if has(get("year")){linebreak();get("year")}
  })
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",header:folio("i"),header-ascent:27pt,footer:none)
    counter(page).update(2)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(center,[
        The Graduate College
        #linebreak()
        North Carolina Agricultural and Technical State University
        #v(30pt)
        This is to certify that the #type-full of
        #v(30pt)
        #name
        #v(30pt)
        has met the #type-name requirements of
        #linebreak()
        North Carolina Agricultural and Technical State University
        #v(30pt)
        Greensboro, North Carolina
        #linebreak()
        #get("year")
        #v(30pt)
        Approved by:
      ])
      if not meta.is_blind{
        let entries=((get("advisor"),[Major Professor]),)+committee.map(x=>(x,[Committee Member]))+((get("department_chair"),[Department Chair]),)
        grid(columns:(1fr,1fr),column-gutter:1in,row-gutter:10pt,align:(left+top,left+top),..entries.map(x=>sign(x.first(),x.last())))
        if has(get("dean")){align(center,block(width:2.6in,align(left,sign(get("dean"),[Dean, The Graduate College]))))}
      }
    }
    pagebreak(weak:true)
    align(right+bottom,[
      © Copyright by
      #linebreak()
      #name
      #linebreak()
      #get("year")
    ])
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justify)
    if not meta.is_blind and has(at("vita")){major([Biographical Sketch],at("vita"),outlined:false)}
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"),outlined:false)}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"),outlined:false)}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{
          if app-count>1{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) ]}else{[Appendix ]}
        }else if e.element.numbering==none{[]}
        else if e.level==1{[CHAPTER #counter(heading).at(e.element.location()).first(). ]}
        else{[#e.prefix()]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    },outlined:false)
    for (k,n) in ((image,[List of Figures]),(table,[List of Tables])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{major(n,{
          set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
          outline(title:none,target:target)
        })}
      }
    }
    if has(at("abbreviations")){major([List of Abbreviations],at("abbreviations"))}
    if has(at("symbols")){major([List of Symbols],at("symbols"))}
    pagebreak(weak:true)
    set page(numbering:"1",header:folio("1"))
    counter(page).update(1)
    if has(at("abstract")){major([Abstract],at("abstract"))}
    pagebreak(weak:true)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #if chapter-fig and counter(heading).get().first()>0{[#counter(heading).get().first().]}#counter(figure.where(kind:table)).display("1") Cont.]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justify)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:3):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:4):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:5):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:6):set heading(numbering:if numbered{"1.1"}else{none})
    show heading:set text(size:12pt,weight:"regular")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
      CHAPTER #context counter(heading).display("1")
      #linebreak()
      #it.body
    ]))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,strong[
      #if numbered{[#context counter(heading).display("1.1") ]}#it.body
    ]))
    show heading.where(level:3):it=>strong[#if numbered{[#context counter(heading).display("1.1") ]}#it.body. ]
    show heading.where(level:4):it=>strong(emph[#if numbered{[#context counter(heading).display("1.1") ]}#it.body. ])
    show heading.where(level:5):it=>emph[#if numbered{[#context counter(heading).display("1.1") ]}#it.body. ]
    show heading.where(level:6):it=>[#if numbered{[#context counter(heading).display("1.1") ]}#it.body. ]
    set figure(numbering:if chapter-fig{n=>[#if counter(heading).get().first()>0{[#counter(heading).get().first().]}#n]}else{"1"},gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(left,if it.kind==table{
        [#it.supplement #context it.counter.display(it.numbering)]
        linebreak()
        emph(it.body)
      }else{
        [#emph[#it.supplement #context it.counter.display(it.numbering).] #it.body]
      })
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:12pt)
    let reset-objects()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
    }
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(3,4,5,6))){
        if is-top(node){pagebreak(weak:true);if chapter-fig{reset-objects()}}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead,justify:false)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if app-count>1{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,emph[
        Appendix#if app-count>1{[ #context counter(heading).display("A")]}
        #linebreak()
        #it.body
      ]))
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(left,[Table #if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}.#counter(figure.where(kind:table)).display("1") Cont.]))
      })
      set figure(numbering:n=>[#if app-count>1{numbering("A",counter(heading).get().first())}else{"A"}.#n],outlined:false)
      if not app-nodes.any(is-top){reset-objects();heading(level:1,[Supplementary Material])}
      for node in seq(oni-run-in-headings(at("appendix"),levels:(3,4,5,6))){
        if is-top(node){pagebreak(weak:true);reset-objects()}
        node
      }
    }
  }
}
