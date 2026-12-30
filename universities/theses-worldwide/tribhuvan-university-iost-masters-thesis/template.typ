#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let dash(x)=if has(x){x}else{[–]}
  let author=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let named=not meta.is_blind
  let degree=p("degree",default:"msc")
  let degree-full=if degree=="msc"{"Master of Science (M. Sc.)"}else if degree=="mtech"{"Master of Technology (M. Tech.)"}else if degree=="mds"{"Master in Data Science (MDS)"}else if degree=="mit"{"Master in Information Technology (MIT)"}else if degree=="mms"{"Master in Mountain and Mountaineering Science (MMS)"}else{p("other_degree",default:"Master’s degree")}
  let subject=dash(p("subject"))
  let department=dash(p("department"))
  let campus=dash(p("campus"))
  let school="Institute of Science and Technology"
  let year=dash(p("date"))
  let lead=6pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:"en",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  let centered(body,size:14pt,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(size:size,weight:weight,body))
  })
  let image-only(body,alt)={
    show image:set image(alt:alt)
    show figure.where(kind:image):set figure(numbering:none,outlined:false)
    show figure.where(kind:image):it=>{
      let q=oni-parts(it)
      if q==none{it}else{q.body}
    }
    body
  }
  let cover()={
    centered(meta.title,size:18pt)
    v(28pt)
    if has(s("logo")){align(center,image-only(s("logo"),"Tribhuvan University emblem"))}
    v(1fr)
    centered([A thesis submitted for the partial fulfillment of the requirements for the #degree-full Degree in #subject])
    v(24pt)
    centered([Submitted to the #linebreak() #department #linebreak() #campus #linebreak() #school #linebreak() Tribhuvan University #linebreak() NEPAL])
    v(24pt)
    centered([By],weight:"regular")
    centered(dash(author))
    if named{centered([Exam Roll No. #dash(p("exam_roll")), T.U. Registration No. #dash(p("registration"))])}
    v(1fr)
    centered(upper(year))
  }
  cover()
  pagebreak()
  pagebreak()
  counter(page).update(1)
  [#metadata(none)<iost-inner-cover>]
  cover()
  pagebreak()
  set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))),footer-descent:50%)
  set heading(numbering:none)
  show heading:set text(size:16pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:0pt,below:lead+10pt)
  show heading.where(level:1):set align(center)
  let section(title,body,listed:true)={
    pagebreak(weak:true)
    heading(numbering:none,outlined:listed,title)
    body
  }
  let signature(label,name,designation:"",dept:"",inst:"",university:true)=block(width:100%,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:40mm,stroke:.5pt)
    if has(label){strong(label);linebreak()}
    if has(name){name;linebreak()}else{[–];linebreak()}
    if has(designation){designation;linebreak()}
    if has(dept){dept;linebreak()}
    if has(inst){inst;linebreak()}
    if university{[Tribhuvan University];linebreak()}
    [Kathmandu, Nepal]
  })
  if named{
    section("Declaration",{
      if has(s("declaration")){s("declaration")}else{
        [This thesis entitled “#strong(meta.title)” which is being submitted to the #department, #campus, Institute of Science and Technology (IoST), Tribhuvan University, Nepal for the partial fulfillment of the requirement to the #degree-full Degree in #subject has been carried out by me under the supervision of #strong(dash(p("supervisor")))#if has(p("co_supervisor")){[ and co-supervision of #p("co_supervisor")]} at #department, #campus. This work is original and has not been submitted earlier in part or full in this or any other form to any other institution for the award of any degree.]
      }
      v(42pt)
      block(width:100%,{
        set par(justify:false)
        line(length:40mm,stroke:.5pt)
        strong(dash(author))
        parbreak()
        [Date: #year]
      })
    })
    section("Recommendation",{
      if has(s("recommendation")){s("recommendation")}else{
        [This is to recommend that #strong(dash(author)) has carried out the thesis entitled “#strong(meta.title)” for the partial fulfillment of the requirement of #degree-full in #subject under my/our supervision. To my/our knowledge, this work has not been submitted to any other institution for any academic degree. The student has fulfilled all the requirements of the #department, #campus, Institute of Science and Technology (IoST), Tribhuvan University, Nepal for the submission of the thesis for the #degree-full degree in #subject.]
      }
      v(32pt)
      signature("Supervisor",p("supervisor"),designation:p("supervisor_title"),dept:p("department"),inst:p("campus"))
      if has(p("co_supervisor")){
        v(18pt)
        signature("Co-Supervisor",p("co_supervisor"),designation:p("co_supervisor_title"),dept:p("department"),inst:p("campus"))
      }
      v(20pt)
      centered(year,size:12pt)
    })
    pagebreak(weak:true)
    if has(s("letterhead")){align(center,image-only(s("letterhead"),"Tribhuvan University department letterhead"))}
    else{centered([#department #linebreak() #campus],size:12pt)}
    v(12pt)
    heading(numbering:none,outlined:true)[Letter of Approval]
    if has(s("approval")){s("approval")}else{
      [The thesis work entitled “#strong(meta.title)” submitted at the #department, #campus, Institute of Science and Technology, Tribhuvan University by #strong(dash(author)) has been accepted for the partial fulfillment of #degree-full in #subject.]
      v(20pt)
      grid(columns:(1fr,1fr),column-gutter:14mm,row-gutter:20pt,align:left+top,
        signature("External Examiner",p("external"),designation:p("external_title"),dept:p("external_department"),inst:p("external_institution"),university:false),
        signature("Internal Examiner",p("internal"),designation:p("internal_title"),dept:p("department"),inst:p("campus")),
        signature("Supervisor",p("supervisor"),designation:p("supervisor_title"),dept:p("department"),inst:p("campus")),
        if has(p("co_supervisor")){signature("Co-Supervisor",p("co_supervisor"),designation:p("co_supervisor_title"),dept:p("department"),inst:p("campus"))}else{[]},
        if has(p("coordinator")){signature("Coordinator",p("coordinator"),dept:p("department"),inst:p("campus"))}else{[]},
        signature("Head of the Department",p("head"),dept:p("department"),inst:p("campus")))
      v(24pt)
      centered(year,size:12pt)
    }
  }
  if named and has(s("acknowledgements")){
    section("Acknowledgements",{
      set par(leading:lead,spacing:12pt,justify:true)
      s("acknowledgements")
      v(32pt)
      line(length:50mm,stroke:.5pt)
      parbreak()
      author
      parbreak()
      year
    })
  }
  if has(s("abstract")){
    section("Abstract",{
      s("abstract")
      if meta.keywords_list.len()>0{
        v(10pt)
        text(size:10pt,style:"italic",[Keywords: #meta.keywords_list.join(", ")])
      }
    })
  }
  if has(s("abstract-ne")){
    section(text(font:latin-serif,lang:"ne",size:18pt)[शोधसार],{
      set text(font:latin-serif,lang:"ne",size:12pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      s("abstract-ne")
      if has(p("keywords_ne")){
        v(10pt)
        text(size:10pt,style:"italic",[शब्द कुञ्जिका: #p("keywords_ne")])
      }
    })
  }
  if has(s("abbreviations")){section("List of Abbreviations and Acronyms",s("abbreviations"))}
  if has(s("symbols")){section("List of Symbols",s("symbols"))}
  let body-marker=<iost-body>
  let tabsel=selector(figure.where(kind:table,outlined:true)).after(body-marker)
  let figsel=selector(figure.where(kind:image,outlined:true)).after(body-marker)
  let page-no()={
    block(width:100%,align(right,strong([Page No.])))
    v(9pt)
  }
  let listing(title,target)=context if query(target).len()>0{
    section(title,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      page-no()
      show outline.entry:e=>link(e.element.location(),e.indented(strong([#e.prefix():]),[#e.body() #box(width:1fr) #e.page()]))
      outline(title:none,target:target)
    })
  }
  listing("List of Tables",tabsel)
  listing("List of Figures",figsel)
  let hn(..ns)={
    let n=ns.pos()
    if n.len()==1{[Chapter #n.first() #linebreak()#n.first().]}
    else{numbering("1.1.",..n)}
  }
  pagebreak(weak:true)
  heading(numbering:none,outlined:true)[Table of Contents]
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    page-no()
    context{
      let loc=query(<iost-inner-cover>).first().location()
      link(loc,[Inner Cover Page #box(width:1fr) #numbering("i",counter(page).at(loc).first())])
    }
    show outline.entry:e=>{
      let h=e.element
      if h.func()==heading and h.numbering==hn and h.level==1{
        let n=counter(heading).at(h.location()).first()
        link(h.location(),block(width:100%,{
          set text(size:14pt,weight:"bold")
          [Chapter #n]
          parbreak()
          [#n. #e.body() #box(width:1fr) #e.page()]
        }))
      }else{link(h.location(),e.indented(e.prefix(),[#e.body() #box(width:1fr) #e.page()]))}
    }
    outline(title:none,depth:4,indent:12pt)
  }
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  [#metadata(none)<iost-body>]
  set heading(numbering:hn)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading:set align(left)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+10pt)
  show figure.where(kind:image):set figure(numbering:"1",supplement:[Figure])
  show figure.where(kind:table):set figure(numbering:"1",supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering): ])}#it.body])
  })
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(i)",supplement:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading{
      if e.numbering==none{link(it.target,e.body)}
      else if e.level==1 and e.numbering==hn{link(it.target,[Chapter #counter(heading).at(e.location()).first()])}
      else{it}
    }else if e!=none and e.func()==math.equation{
      link(it.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{it}
  }
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:hn):h=>{pagebreak(weak:true);h}
    set par(spacing:12pt)
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:lead,hanging-indent:14pt)
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    let ap(..ns)={let nn=ns.pos();if nn.len()==1{[Appendix #numbering("A",nn.first())]}else{numbering("A.1",..nn)}}
    set heading(numbering:ap)
    show heading.where(level:1):set align(center)
    show heading.where(level:1,numbering:ap):h=>{pagebreak(weak:true);h}
    s("appendix")
  }
}
