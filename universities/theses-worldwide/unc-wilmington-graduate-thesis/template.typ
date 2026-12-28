#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"Dissertation"}else{"Thesis"}
  let mode=get("chapter_style",d:"numbered")
  let numbered=mode!="unnumbered"
  let fonts=latin-serif
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or (not meta.is_blind and (has(at("acknowledgements")) or has(at("dedication"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let committee=get("committee").split("\n").filter(x=>x!="")
  let sig=get("signatures")=="signed"
  let sign(n,role:none,w:2.5in)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if sig{v(18pt);pdf.artifact(line(length:w,stroke:.6pt));linebreak()}
    n
    if not sig{linebreak();v(4pt);pdf.artifact(line(length:w,stroke:.5pt))}
    if role!=none{linebreak();role}
  })
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:fonts,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  if not sig and not doc{v(25pt)}
  align(center,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    upper(meta.title)
    if has(name){v(38pt);name}
    v(if sig{28pt}else{55pt})
    [A #type-name Submitted to the]
    linebreak()
    [University of North Carolina Wilmington in Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("academic_unit")){v(26pt);get("academic_unit")}
    v(13pt)
    [University of North Carolina Wilmington]
    if has(get("graduation_year")){v(13pt);get("graduation_year")}
    if not meta.is_blind and (committee.len()>0 or has(get("chair")) or has(get("dean"))){
      v(if sig{16pt}else{26pt})
      [Approved by]
      v(if sig{16pt}else{26pt})
      [Advisory Committee]
      let members=committee
      if members.len()>0{
        v(if sig{4pt}else{26pt})
        grid(columns:(1fr,1fr),column-gutter:16pt,row-gutter:8pt,align:(center+top,center+top),..members.map(m=>sign(m,w:100%)))
      }
      if has(get("chair")){v(if sig{8pt}else{28pt});sign(get("chair"),role:[Chair])}
      v(if sig{10pt}else{22pt})
      [Accepted By]
      v(if sig{8pt}else{26pt})
      sign(get("dean"),role:[Dean, Graduate School])
    }
  })
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:21pt)
    counter(page).update(2)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong(upper(it.body))))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(get("journal_name")){
      pagebreak(weak:true)
      [#metadata(none)<uncw-journal-page>]
      align(center,[
        This #lower(type-name) has been prepared in the style and format
        #linebreak()
        consistent with the journal
        #linebreak()
        #get("journal_name").
      ])
    }
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      if has(get("journal_name")){
        context{
          let a=query(<uncw-journal-page>).first(default:none)
          if a!=none{link(a.location(),[JOURNAL PAGE #box(width:1fr,repeat([.],gap:.07em)) #numbering("i",counter(page).at(a.location()).first())]);parbreak()}
        }
      }
      show outline.entry:e=>block(above:15.6pt,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) ]}
        else if e.level==1 and mode=="chapter"{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{[#e.prefix()]},
        [#if e.level==1 and mode=="numbered"{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")){major([ABSTRACT],at("abstract"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{major(n,{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          grid(columns:(1fr,auto),if k==table{[Table]}else{[Figure]},[Page])
          show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
            [#counter(figure.where(kind:k)).at(e.element.location()).first().],
            [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
          )))
          outline(title:none,target:target)
        })}
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:21pt)
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
      #if numbered{if mode=="chapter"{[Chapter #context counter(heading).display("1"): ]}else{[#context counter(heading).display("1") ]}}
      #if mode=="numbered"{upper(it.body)}else{it.body}
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    show heading.where(level:6):set text(weight:"regular")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:10pt)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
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
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
        APPENDIX #context counter(heading).display("A"): #upper(it.body)
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
