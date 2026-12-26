#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let student=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let degree=m("degree",d:"Doctor of Philosophy")
  let doctorate=degree in ("Doctor of Philosophy","Other doctoral degree")
  let name=if degree in ("Other doctoral degree","Other master's degree"){m("other_degree")}else{degree}
  let abbrev=if has(m("degree_abbreviation")){m("degree_abbreviation")}else{("Doctor of Philosophy":"Ph.D.","Master of Arts":"M.A.","Master of Science":"M.S.","Master of Fine Arts":"M.F.A.").at(degree,default:"")}
  let genre=if doctorate{"Dissertation"}else{"Thesis"}
  let department=m("department")
  let date=m("graduation_date")
  let sz=float(m("body_size",d:"11"))*1pt
  let family=if m("font_family",d:"sans")=="sans"{latin-sans}else{latin-serif}
  let pitch=2.04*sz
  let lead=pitch - sz
  let single=.15*sz
  let margin=(left:if m("hardbound",d:false){1.5in}else{1in},right:1in,y:1in)
  let manuscript=m("manuscript_format",d:false)
  let signed=m("approval_format",d:"ETD typed names")=="Standalone signature copy"
  let title=m("title")
  let advisor=private("advisor")
  let committee=private("committee").split(regex(";\\s*")).filter(has)
  let degrees=private("previous_degrees").split(regex(";\\s*")).filter(has)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let level(x)=if x!=none and x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let body=seq(s("body"))
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set document(title:if has(title){title}else{"Thesis"},author:if has(student){(student,)}else{()})
  set page(paper:"us-letter",margin:margin,numbering:"i",header:none,footer:none,footer-descent:24pt+(12pt - sz))
  set text(font:family,size:sz,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let major(c,listed:true,kind:[Front matter],where:center)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:kind)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set align(where)
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(c)
  }
  let full=has(student) or ("abstract","body","bibliography","appendix","acknowledgements","preface").any(k=>has(s(k)))
  if has(s("abstract")) and m("include_abstract_page",d:true){
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      let a=if has(private("abstract_author")){private("abstract_author")}else{upper(student)}
      grid(columns:(60%,1fr),column-gutter:10pt,align:(left+top,right+top),
        [#a#if has(a) and has(abbrev){[, #abbrev]}#if has(date){if has(a){[, #date]}else{date}}],upper(department))
      {
        set heading(numbering:none,outlined:true,supplement:[Abstract title])
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading:set block(above:lead,below:lead+pitch,sticky:true)
        heading([#upper(title)#if has(m("abstract_page_count")){[ (#m("abstract_page_count") PP.)]}])
      }
      if has(advisor){[#genre Advisor: #advisor];parbreak()}
      v(pitch)
      {
        set par(first-line-indent:.5in,leading:lead,spacing:lead)
        s("abstract")
      }
    }
    fresh()
  }
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      v(if doctorate{45pt}else{68pt})
      if has(title){upper(title)}
      v(if doctorate{2*pitch}else{5*pitch})
      [A #lower(genre) submitted]
      linebreak()
      [to Kent State University in partial fulfillment]
      linebreak()
      [of the requirements for the]
      linebreak()
      [degree of #name]
      v(if doctorate{4*pitch}else{3*pitch})
      if has(student){[by];v(pitch);student;v(2*pitch)}
      if has(date){date;linebreak()}
      [© Copyright]
      linebreak()
      [All rights reserved]
      if m("copyright_exclusion",d:false){linebreak();[Except for previously published materials]}
    })
  }
  if full{
    if named and has(student){
      fresh()
      page(paper:"us-letter",margin:(top:2in,left:1.5in,right:1in,bottom:1in),header:none,footer:none,numbering:"i",{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        align(center,[
          #genre written by
          #linebreak()
          #student
          #for d in degrees{linebreak();d}
          #if has(name) and has(date){linebreak();[#if has(abbrev){abbrev}else{name}, Kent State University, #date.split(" ").last()]}
        ])
        let signature(who,role)=block(width:100%,above:0pt,below:sz*2.15,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          grid(columns:(52%,1fr),column-gutter:5pt,align:(left+bottom,left+bottom),
            if signed{
              block(width:100%,{line(length:100%,stroke:.5pt);if has(who){who}})
            }else{block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),if has(who){who}else{v(sz)})},
            if has(role){[, #role]}else{[]})
        })
        v(1fr)
        align(center,[Approved by])
        v(sz)
        signature(advisor,if doctorate{"Chair, Doctoral Dissertation Committee"}else{"Advisor"})
        if doctorate{
          for (i,n) in committee.enumerate(){
            signature(n,if i==0{"Members, Doctoral Dissertation Committee"}else{""})
          }
          v(pitch/2)
          align(center,[Accepted by])
          v(sz)
        }
        signature(private("department_chair"),if has(department){if department.starts-with("Department") or department.starts-with("School"){[Chair, #department]}else{[Chair, Department of #department]}}else{[Department Chair]})
        signature(private("dean"),[Dean, College of Sciences & Humanities])
        v(54pt)
      })
    }
    set page(numbering:"i",footer:folio("i"))
    fresh()
    if body.any(x=>level(x)>0) or ("abstract","bibliography","appendix","acknowledgements","preface").any(k=>has(s(k))){
      major([TABLE OF CONTENTS],where:left)
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show outline.entry:it=>{
          let h=it.element
          if h.func()==heading{
            let t=if h.supplement==[Abstract title]{[ABSTRACT]}else if h.level==1 or manuscript{upper(h.body)}else{h.body}
            let prefix=if h.supplement==[Chapter]{box(width:.5in,numbering("I.",counter(heading).at(h.location()).first()))}else if h.supplement==[Appendix] and h.numbering!=none{box(width:.5in,[#numbering(h.numbering,..counter(heading).at(h.location())).])}else{it.prefix()}
            let row=it.indented(prefix,[#t #box(width:1fr,repeat([.],gap:.15em)) #it.page()])
            let content=link(h.location(),if h.supplement in ([Chapter],[Section],[Appendix],[Appendix section]){pad(left:.5in,row)}else{row})
            if h.level==1{block(above:if h.supplement==[Chapter]{lead+pitch/2}else{lead},below:lead,content)}else{content}
          }else{it}
        }
        context{
          let front=selector(heading.where(outlined:true,supplement:[Front matter])).or(heading.where(outlined:true,supplement:[Abstract title]))
          let main=selector(heading.where(outlined:true,supplement:[Chapter])).or(heading.where(outlined:true,supplement:[Section]))
          let end=heading.where(outlined:true,supplement:[End matter])
          let app=selector(heading.where(outlined:true,supplement:[Appendix])).or(heading.where(outlined:true,supplement:[Appendix section]))
          if query(front).len()>0{outline(title:none,target:front,indent:.5in)}
          if query(main).len()>0{
            block(above:lead+pitch/2,below:lead,[CHAPTERS])
            outline(title:none,target:main,indent:.5in)
          }
          if query(end).len()>0{outline(title:none,target:end,indent:.5in)}
          if query(app).len()>0{
            block(above:lead+pitch/2,below:lead,[APPENDICES])
            outline(title:none,target:app,indent:.5in)
          }
        }
      }
      fresh()
    }
    context{
      for (k,lab) in ((image,[LIST OF FIGURES]),(table,[LIST OF TABLES])){
        if query(figure.where(kind:k,outlined:true)).len()>3{
          major(lab,where:left)
          {
            set par(first-line-indent:0pt,leading:lead,spacing:lead)
            show outline.entry:it=>link(it.element.location(),it.indented([#it.prefix().],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
            outline(title:none,target:figure.where(kind:k,outlined:true))
          }
          fresh()
        }
      }
    }
    if has(s("preface")){major([Preface]);s("preface");fresh()}
    if named and has(s("acknowledgements")){major([Acknowledgments]);s("acknowledgements");fresh()}
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    fresh()
    set table(align:left+top,inset:(x:5pt,y:4pt))
    show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
    set figure(numbering:"1",gap:7pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%,sticky:true)
    show figure:set block(above:lead,below:lead)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(s("body")){
      set heading(numbering:none,outlined:true,supplement:[Section])
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show heading.where(level:1):h=>{
        fresh()
        v(1in)
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:sz,weight:"regular",[#numbering("I.",counter(heading).at(h.location()).first()) #upper(h.body)])))
      }
      for it in body{
        if level(it)==1{
          set heading(numbering:"I.",supplement:[Chapter])
          it
        }else{it}
      }
    }
    if has(s("bibliography")){
      fresh()
      v(1in)
      major([REFERENCES],kind:[End matter])
      render-bib(s("bibliography"),size:sz,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      let app=seq(s("appendix"))
      let n=app.filter(x=>level(x)==1).len()
      fresh()
      page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none,{
        v(1in)
        align(center,text(size:sz,weight:"regular",[APPENDICES]))
      })
      counter(heading).update(0)
      let app-lead=if m("appendix_single_space",d:false){single}else{lead}
      set par(leading:app-lead,spacing:app-lead,first-line-indent:(amount:.5in,all:true))
      set heading(numbering:none,supplement:[Appendix section],outlined:true)
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show heading.where(level:1):h=>{
        fresh()
        v(1in)
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:sz,weight:"regular",[
          APPENDIX#if n>1{[ #numbering("A",counter(heading).at(h.location()).first())]} #upper(h.body)
        ])))
      }
      if n==0{fresh();v(1in);major([APPENDIX],kind:[Appendix])}
      for it in app{
        if level(it)==1{
          set heading(numbering:if n>1{"A"}else{none},supplement:[Appendix])
          it
        }else{it}
      }
    }
  }
}
