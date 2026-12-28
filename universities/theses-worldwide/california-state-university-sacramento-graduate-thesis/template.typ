#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let kind=get("document_kind",d:"thesis")
  let doc=kind in ("dissertation","aud")
  let proj=kind in ("project","dpt")
  let collaboration=get("collaboration",d:"solo")
  let multi=not doc and kind!="dpt" and collaboration!="solo"
  let names=if meta.is_blind {()} else if multi{meta.authors.map(a=>a.name)}else if meta.authors.len()>0{(meta.authors.first().name,)}else{()}
  let name=names.join(" and ")
  let dept=if kind=="dpt"{"Physical Therapy"}else{get("department")}
  let degree=if kind=="dpt"{"Doctor of Physical Therapy"}else if kind=="aud"{"Doctor of Audiology"}else{get("degree_name")}
  let type-name=if kind=="dissertation"{"Dissertation"}else if kind=="aud"{"Doctoral Research Project"}else if kind=="dpt"{"Doctoral Project"}else if proj{"Project"}else{"Thesis"}
  let size-key=get("font_size",d:"12")
  let sz=if size-key=="10"{10pt}else if size-key=="11"{11pt}else{12pt}
  let lead=sz*1.3
  let single=sz*.15
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("preface"))
    or has(at("illustrations"))
    or has(at("software_specifications"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements")) or has(at("vita"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let reference-title=if get("bibliography_heading")=="bibliography"{[Bibliography]}else if get("bibliography_heading")=="works-cited"{[Works Cited]}else{[References]}
  let roman= context align(center,counter(page).display("i"))
  let arabic=context {
    let anchor=query(<sac-body-start>).first(default:none)
    if anchor!=none {
      align(right,str(here().page()-anchor.location().page()+1))
    }
  }
  let all-names={
    for n in names {n;linebreak()}
  }
  let sign(n,width:4.6in)=block(width:width,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(32pt)
    pdf.artifact(line(length:100%,stroke:.5pt))
    linebreak()
    n
  })
  let committee=get("committee").split("\n").filter(x=>x!="")
  let margins=(left:1.5in,right:1in,top:1.5in,bottom:1in)
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,lang:"en",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  {
    set align(center)
    if doc{
      {set par(leading:single,spacing:single);upper(meta.title)}
      v(1fr)
      if names.len()>0{all-names}
      if has(get("prior_degrees")){for d in get("prior_degrees").split("\n").filter(x=>x!=""){d;linebreak()}}
      v(1fr)
      upper(type-name)
      v(15pt)
      {set par(leading:single,spacing:single)
        [Submitted in partial fulfillment of]
        linebreak()
        [the requirements for the degree of]
        if has(degree){linebreak();upper(degree)}
        if kind!="aud" and has(get("major")){linebreak();[in];linebreak();upper(get("major"))}
        linebreak()
        [at]
        linebreak()
        [CALIFORNIA STATE UNIVERSITY, SACRAMENTO]
      }
    }else{
      upper(meta.title)
      v(1fr)
      [A #if kind=="dpt"{"Comprehensive Case Analysis Doctoral Project"}else{type-name}]
      if has(dept){linebreak();[Presented to the faculty of the Department of #dept]}
      if multi and collaboration=="different" and has(get("second_department")){linebreak();[Presented to the faculty of the Department of #get("second_department")]}
      linebreak()
      [California State University, Sacramento]
      v(1fr)
      {set par(leading:single,spacing:single)
        [Submitted in partial satisfaction of]
        linebreak()
        [the requirements for the degree of]
        if has(degree){linebreak();upper(degree)}
        if kind!="dpt" and has(get("major")){linebreak();[in];linebreak();get("major")}
        if has(get("concentration")){linebreak();[(#get("concentration"))]}
        if multi and collaboration=="different" and has(get("second_degree")){
          linebreak()
          [and]
          linebreak()
          upper(get("second_degree"))
          if has(get("second_major")){linebreak();[in];linebreak();get("second_major")}
        }
      }
      if names.len()>0{
        v(1fr)
        [by]
        linebreak()
        all-names
      }
    }
    v(1fr)
    if has(get("semester")){upper(get("semester"))}
    if has(get("year")){linebreak();get("year")}
  }
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:roman,footer-descent:1pt)
    counter(page).update(2)
    if get("copyright")=="yes" and not meta.is_blind{
      align(center+horizon,[
        #sym.copyright #get("year")
        #linebreak()
        #all-names
        #linebreak()
        ALL RIGHTS RESERVED
      ])
      pagebreak(weak:true)
    }
    align(center,[
      #upper(meta.title)
      #v(40pt)
      A #type-name
      #linebreak()
      by
      #linebreak()
      #all-names
    ])
    v(30pt)
    if doc {align(center,[Approved by #type-name Committee:])}else{[Approved by:]}
    if not meta.is_blind{
      for n in committee{if doc{align(center,sign(n))}else{sign(n)}}
      if doc{
        v(30pt)
        align(center,[#upper(get("semester")) #get("year")])
      }else{
        sign([Date],width:3.2in)
      }
    }
    pagebreak(weak:true)
    if doc{align(center,upper(meta.title));v(24pt)}
    [#if multi{[Students:]}else{[Student:]} #name]
    v(28pt)
    [I certify that #if multi{[these students have]}else{[this student has]} met the requirements for format contained in the University format manual, and this #lower(type-name) is suitable for electronic submission to the library and credit is to be awarded for the #lower(type-name).]
    if not meta.is_blind{
      v(60pt)
      grid(columns:(1fr,1.45in),column-gutter:.5in,
        sign(get("format_approver"),width:100%),
        sign([Date],width:100%)
      )
    }
    if not doc and has(dept){[Department of #dept]}
    if multi and collaboration=="different"{
      if not meta.is_blind{
        v(18pt)
        grid(columns:(1fr,1.45in),column-gutter:.5in,
          sign(get("second_format_approver"),width:100%),
          sign([Date],width:100%)
        )
      }
      if has(get("second_department")){[Department of #get("second_department")]}
    }
    pagebreak(weak:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not doc and not meta.is_blind and has(at("vita")){block(width:100%,above:6pt,below:6pt,[The curriculum vitae is included in the dissertation or Doctoral Research Project format. Choose the appropriate document kind.])}
    if doc {
      for (k,n) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS]),("preface",[PREFACE]),("vita",[CURRICULUM VITAE])){
        if has(at(k)) and (k not in ("dedication","acknowledgements","vita") or not meta.is_blind){major(n,at(k))}
      }
    }
    if has(at("abstract")){
      major([Abstract],{
        {
          set align(center)
          set par(first-line-indent:0pt,leading:lead)
          [of]
          linebreak()
          upper(meta.title)
          v(20pt)
          [by]
          linebreak()
          all-names
        }
        at("abstract")
        if not doc and not meta.is_blind and committee.len()>0{
          sign(committee.first())
          if multi and collaboration=="different" and committee.len()>1{sign(committee.at(1))}
          sign([Date],width:3.2in)
        }
      },outlined:false)
    }
    if not doc{
      for (k,n) in (("preface",[PREFACE]),("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
        if has(at(k)) and (k=="preface" or not meta.is_blind){major(n,at(k))}
      }
    }
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(right,[Page])
      show outline.entry:e=>block(above:if e.level==1{lead+2pt}else{lead},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()). ]}else{[#counter(heading).at(e.element.location()).first(). ]},
        [#if e.level==1 and e.element.numbering!=none and e.element.supplement!=[Appendix]{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.3in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:lead,spacing:lead)
            grid(columns:(1fr,auto),if k==table{[Table]}else{[Figure]},[Page])
            outline(title:none,target:target)
          })
        }
      }
    }
    for (k,n) in (("illustrations",[ILLUSTRATIONS]),("software_specifications",[SOFTWARE SPECIFICATIONS])){
      if has(at(k)){major(n,at(k))}
    }
    pagebreak(weak:true)
    set page(numbering:"1",header:arabic,header-ascent:32pt,footer:none)
    counter(page).update(1)
    [#metadata(none)<sac-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      Chapter #context counter(heading).display("1")
      #linebreak()
      #upper(it.body)
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):it=>underline(it)
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(size:sz)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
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
    show table.cell:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      if doc{major([APPENDICES],[])}
      counter(heading).update(0)
      set heading(numbering:"A.",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        Appendix #context counter(heading).display("A")
        #linebreak()
        #it.body
      ]))
      let nodes=seq(at("appendix"))
      if not nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major(if doc{upper(reference-title)}else{reference-title},{
        set par(first-line-indent:0pt,leading:single,spacing:sz+single)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:sz+single)
      })
    }
  }
}
