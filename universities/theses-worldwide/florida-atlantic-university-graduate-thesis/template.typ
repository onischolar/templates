#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let who=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let selection=m("degree",d:"Doctor of Philosophy")
  let degree=if selection.starts-with("Other"){m("other_degree")}else{selection}
  let work=if selection.starts-with("Master") or selection=="Other master's degree"{"thesis"}else{"dissertation"}
  let advisor=private("advisor")
  let co=private("co_advisor")
  let signers=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let year=m("graduation_year")
  let size=int(m("body_size",d:"12"))*1pt
  let title-style=m("title_style",d:"Uppercase")
  let title-text(c)={
    let x=if title-style.starts-with("Uppercase"){upper(c)}else{c}
    text(size:size,weight:if title-style.ends-with("bold"){"bold"}else{"regular"},x)
  }
  let lh=size*2.3
  let lead=lh - size
  let single=size*.15
  let family=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let dedication=state("fau-dedication",false)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    p.words
    if p.above{
      block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
      v(7pt)
      block(width:100%,above:0pt,below:0pt,align(left,p.body))
    }else{
      align(center,p.body)
      block(width:100%,above:6pt,align(left,p.captions))
    }
    if p.note!=none{block(above:5pt,align(left,text(size:size,p.note)))}
    p.footnotes
  })
  set document(title:if has(m("title")){m("title")}else{"Thesis"},author:if has(who){(who,)}else{()})
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,y:1in),numbering:none,header:none,footer:none,footer-descent:3pt)
  set text(font:family,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:true)
  show link:it=>if type(it.dest)==str{it.body}else{it}
  let fresh()=pagebreak(weak:true)
  let major-start()={fresh();v(1in)}
  let folio(style)=context if not dedication.get(){align(center,counter(page).display(style))}
  let field-line(c)=block(width:100%,above:0pt,below:0pt,c)
  let title-block()=align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if has(m("title")){title-text(m("title"))}
    if has(who){linebreak();[by];linebreak();who}
  })
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    v(1in)
    title-block()
    v(1fr)
    align(center,{
      [A #upper(work.slice(0,1))#work.slice(1) Submitted to the Faculty of]
      if has(m("college")){linebreak();m("college")}
      linebreak()
      [In Partial Fulfillment of the Requirements for the Degree of]
      if has(degree){linebreak();degree}
    })
    v(1fr)
    align(center,{
      [Florida Atlantic University]
      linebreak()
      [Boca Raton, FL]
      if has(m("graduation_month")) or has(year){
        linebreak()
        [#m("graduation_month") #year]
      }
    })
    v(12pt)
  }
  let complete=has(who) or ("abstract","body","appendix","bibliography","acknowledgements","dedication","vita","nomenclature","abbreviations","symbols").any(k=>has(s(k)))
  let major-title(c,listed:false)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:set text(size:size,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:it=>align(center,title-text(it.body))
    heading(c)
  }
  let sig(n,role:none)=if has(n){
    block(width:100%,breakable:false,{
      line(length:100%,stroke:.6pt)
      linebreak()
      n
      if has(role){linebreak();role}
    })
  }
  let officer(n,role)=if has(n){sig(n,role:role)}
  let advisor-name(n)=n.split(",").first()
  let signature-page()={
    major-start()
    title-block()
    {
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      let plural=has(co)
      if has(advisor) and has(m("department")) and has(m("college")) and has(degree){
        [This #work was prepared under the direction of the candidate’s #work #(if plural{"co-advisors"}else{"advisor"}), Dr. #advisor-name(advisor), Department of #m("department")#(if plural{[, and Dr. #advisor-name(co), Department of #(if has(m("co_department")){m("co_department")}else{m("department")})]}), and has been approved by all members of the supervisory committee. It was submitted to the faculty of the #m("college") and was accepted in partial fulfillment of the requirements for the degree of #degree.]
      }
      v(lh/2)
      let role=if plural{[#upper(work.slice(0,1))#work.slice(1) Co-Advisor]}else{[#upper(work.slice(0,1))#work.slice(1) Advisor]}
      let right-side={
        if has(advisor) or has(co) or signers.len()>0{[SUPERVISORY COMMITTEE:];v(single*3)}
        if has(advisor){sig(advisor,role:role)}
        if has(co){v(8pt);sig(co,role:role)}
        for n in signers{v(8pt);sig(n)}
      }
      let left-side={
        if has(private("department_chair")){officer(private("department_chair"),[Chair#if has(m("department")){[, Department of #m("department")]}])}
        if has(private("college_dean")){v(8pt);officer(private("college_dean"),[Dean#if has(m("college")){[, #m("college")]}])}
      }
      if signers.len()+(if has(advisor){1}else{0})+(if has(co){1}else{0})>3{
        grid(columns:(1fr,1fr),gutter:8pt,align:(left+bottom,left+top),left-side,right-side)
      }else{
        align(right,block(width:3in,right-side))
        v(8pt)
        block(width:3in,left-side)
      }
      if has(private("graduate_dean")){
        v(8pt)
        grid(columns:(3in,1fr),gutter:1in,align:left,
          officer(private("graduate_dean"),[Dean, Graduate College]),
          {
            line(length:100%,stroke:.6pt)
            linebreak()
            [Date]
          })
      }
    }
  }
  if complete{
    set page(numbering:"i",header:none,footer:folio("i"))
    fresh()
    if named and has(who) and has(year){
      align(center+horizon,[Copyright #year by #who])
      fresh()
    }
    if named and has(who) and (has(advisor) or signers.len()>0 or has(private("department_chair")) or has(private("college_dean")) or has(private("graduate_dean"))){
      signature-page()
      fresh()
    }
    if named and has(s("vita")) and m("vita_position",d:"front")=="front"{
      major-start()
      major-title([Vita])
      s("vita")
      fresh()
    }
    if named and has(s("acknowledgements")){
      major-start()
      major-title([Acknowledgements])
      s("acknowledgements")
      fresh()
    }
    if has(s("abstract")){
      major-start()
      major-title([Abstract])
      {
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        let rows=(
          ([Author:],who),
          ([Title:],m("title")),
          ([Institution:],[Florida Atlantic University]),
          ([#upper(work.slice(0,1))#work.slice(1) #(if has(co){"Co-Advisor"}else{"Advisor"}):],advisor),
          ([Co-Advisor:],co),
          ([Degree:],degree),
          ([Year:],year)
        ).filter(r=>has(r.at(1)))
        grid(columns:(1.5in,1fr),row-gutter:lead,align:left+top,..rows.flatten())
      }
      parbreak()
      s("abstract")
      fresh()
    }
    if named and has(s("dedication")){
      major-start()
      dedication.update(true)
      major-title([Dedication])
      s("dedication")
      fresh()
      dedication.update(false)
    }
    let toc=seq(s("body")).any(x=>x!=none and x.func() in (heading,figure)) or ("appendix","bibliography","nomenclature","abbreviations","symbols").any(k=>has(s(k)))
    if toc{
      major-start()
      major-title(if has(m("title")){m("title")}else{[Contents]})
      {
        set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
        show outline.entry:set text(weight:"regular",style:"normal")
        show outline.entry.where(level:1):it=>{
          let body=if it.element.supplement==[Appendix] and it.element.numbering==none{[Appendix: #it.body()]}else{it.body()}
          let title=if title-style.starts-with("Uppercase"){upper(body)}else{body}
          link(it.element.location(),it.indented(it.prefix(),[#title #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        }
        outline(title:none,depth:5,target:heading.where(outlined:true),indent:.25in)
      }
      fresh()
    }
    context{
      for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          major-start()
          major-title(label,listed:true)
          {
            set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
            show outline.entry:it=>link(it.element.location(),it.indented([#it.prefix().],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
            outline(title:none,target:figure.where(kind:kind,outlined:true))
          }
          fresh()
        }
      }
      let eqs=query(math.equation.where(numbering:"(1)"))
      if eqs.len()>0{
        major-start()
        major-title([List of Equations],listed:true)
        {
          set par(first-line-indent:0pt,justify:false)
          for e in eqs{
            let num=numbering(e.numbering,..counter(math.equation).at(e.location()))
            block(link(e.location(),[Equation #num #box(width:1fr,repeat([.],gap:.15em)) #counter(page).at(e.location()).first()]))
          }
        }
        fresh()
      }
    }
    if ("nomenclature","abbreviations","symbols").any(k=>has(s(k))){
      major-start()
      major-title([Nomenclature],listed:true)
      let filled-lists=("nomenclature","abbreviations","symbols").filter(k=>has(s(k)))
      for (i,k) in filled-lists.enumerate(){
        if i>0{parbreak()}
        s(k)
      }
      fresh()
    }
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    fresh()
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set text(size:size,weight:"bold")
    show heading:set block(above:lead+lh/2,below:lead,sticky:true)
    show heading.where(level:2):set align(left)
    show heading.where(level:3):set align(left)
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set text(style:"italic",weight:"regular")
    show heading.where(level:5):set align(left)
    show heading.where(level:5):set text(weight:"regular")
    show figure:set block(above:lead,below:lead)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show figure.caption:set align(left)
    set figure.caption(separator:[. ])
    set table(inset:(x:5pt,y:4pt),align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:size)
    set math.equation(numbering:"(1)")
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("body")){
      let numbered=m("chapter_numbering",d:true)
      set heading(numbering:if numbered{"1.1"}else{none},outlined:true)
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        major-start()
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,title-text([#(if numbered{numbering(it.numbering,..counter(heading).at(it.location()));h(.5em)})#it.body])))
      }
      if not seq(s("body")).any(x=>x!=none and lev(x)==1){v(1in)}
      s("body")
    }
    if has(s("appendix")){
      let count=seq(s("appendix")).filter(x=>x!=none and lev(x)==1).len()
      if count>1{
        major-start()
        major-title([Appendices],listed:true)
        fresh()
      }
      set heading(numbering:if count>1{"A.1"}else{none},supplement:[Appendix],outlined:count<=1)
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        fresh()
        if count<=1{v(1in)}
        block(width:100%,sticky:true,above:0pt,below:lead,align(if count>1{left}else{center},if count>1{text(size:size,weight:"regular",[Appendix #numbering("A",counter(heading).at(it.location()).first()): #it.body])}else{title-text([Appendix: #it.body])}))
      }
      s("appendix")
    }
    if has(s("bibliography")){
      major-start()
      major-title([References],listed:true)
      render-bib(s("bibliography"),size:size,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if named and has(s("vita")) and m("vita_position")=="end"{
      major-start()
      major-title([Vita],listed:true)
      s("vita")
    }
  }
}
