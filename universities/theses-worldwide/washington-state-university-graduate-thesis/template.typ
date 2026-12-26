#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ],())
  let named = not m("is_blind",d:false)
  let student = if named {m("authors",d:()).at(0,default:(:)).at("name",default:"")} else {""}
  let private(k) = if named {m(k)} else {""}
  let degree = m("degree",d:"Doctor of Philosophy")
  let doctoral = degree in ("Doctor of Philosophy","Doctor of Education","Other doctoral degree")
  let registered = if degree in ("Other doctoral degree","Other master's degree"){m("other_degree")}else{degree}
  let short-degree = if has(m("degree_abbreviation")) { m("degree_abbreviation") } else {
    ( "Doctor of Philosophy":"Ph.D.", "Doctor of Education":"Ed.D.", "Master of Science":"M.S.", "Master of Arts":"M.A.", "Master of Fine Arts":"M.F.A.", "Master of Education":"M.Ed." ).at(degree,default:"")
  }
  let genre = if doctoral {"dissertation"} else {"thesis"}
  let discipline = m("discipline")
  let unit = m("department")
  let date = m("graduation_date")
  let title = m("title")
  let sz = float(m("body_size",d:"12"))*1pt
  let family = if m("font_family",d:"serif")=="sans" {latin-sans} else {latin-serif}
  let pitch = 1.15*sz*float(m("line_spacing",d:"2.0"))
  let lead = pitch - sz
  let double = 2.3 * sz - sz
  let single = .15*sz
  let fresh() = pagebreak(weak:true)
  let seq(x) = if x==none {()} else if x.has("children") {x.children} else {(x,)}
  let level(h) = if h!=none and h.func()==heading {h.fields().at("depth",default:1)} else {0}
  let chair = private("committee_chair")
  let second = private("committee_cochair")
  let split-member(v) = v.split(regex("\\s*\\|\\s*"))
  let member-name(v) = split-member(v).first()
  let member-label(v) = {
    let parts=split-member(v)
    [#parts.first()#if parts.len()>1 and has(parts.at(1)){[, #parts.at(1)]}]
  }
  let members=private("committee").split(regex(";\\s*")).filter(has)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set document(title:if has(title){title}else{"Thesis"},author:if has(student){(student,)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,footer-descent:24pt + (12pt - sz))
  set text(font:family,size:sz,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let single-lines(contents)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    contents
  }
  let title-lines()={
    set par(leading:double,spacing:double,first-line-indent:0pt,justify:false)
    align(center,upper(title))
  }
  {
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    if has(title){title-lines()}
    v(3*sz)
    if has(student){
      align(center,[By])
      v(sz)
      align(center,student)
    }
    v(3*sz)
    align(center,[
      A #genre submitted in partial fulfillment of
      #linebreak()
      the requirements for the degree of
    ])
    v(sz)
    if has(registered){
      align(center,upper([#registered#if not doctoral and has(discipline){[ IN #discipline]}]))
    }
    v(2*sz)
    align(center,[
      WASHINGTON STATE UNIVERSITY
      #if has(unit){linebreak();unit}
    ])
    if has(date){v(sz);align(center,upper(date))}
    if m("include_copyright",d:false) and has(student) and has(m("copyright_year")){
      v(2*sz)
      align(center,[© #m("copyright_year") #student #linebreak() All Rights Reserved])
    }
  }
  let actual-body=seq(s("body"))
  let full=has(student) or ("body","abstract","acknowledgements","dedication","abbreviations","acronyms","symbols","bibliography","appendix").any(k=>has(s(k)))
  let major(c,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Section])
    show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    show heading:set text(size:sz,weight:"regular")
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set align(center)
    heading(upper(c))
  }
  if full{
    set page(numbering:"i",footer:folio("i"))
    fresh()
    if named and has(student){
      {
        set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true),justify:false)
        block(above:0pt,{set par(first-line-indent:0pt);[To the Faculty of Washington State University:]})
        parbreak()
        [The members of the Committee appointed to examine the #genre of #student find it satisfactory and recommend that it be accepted.]
        if has(chair) or has(second) or members.len()>0{
          v(2*sz)
          align(right,{
            set par(first-line-indent:0pt,leading:double,spacing:double,justify:false)
            if has(chair){[#member-label(chair), #if has(second){"Co-Chair"}else{"Chair"}];parbreak()}
            if has(second){[#member-label(second), Co-Chair];parbreak()}
            for member in members{member-label(member);parbreak()}
          })
        }
      }
      fresh()
    }
    if has(s("abstract")){
      if has(title){title-lines()}
      v(3*(sz+double))
      {
        set heading(numbering:none,outlined:true,supplement:[Section])
        show heading:set text(size:sz,weight:"regular")
        show heading:set align(center)
        show heading:set block(above:0pt,below:sz,sticky:true)
        show heading:set par(first-line-indent:0pt)
        heading([Abstract])
      }
      align(center,single-lines({
        if has(student){[#student#if has(short-degree){[, #short-degree]}];linebreak()}
        [Washington State University]
        if has(date){linebreak();date}
      }))
      if has(chair) or has(second){
        v(sz)
        align(left,single-lines(if has(second){[Co-Chairs: #member-name(chair) and #member-name(second)]}else{[Chair: #member-name(chair)]}))
      }
      v(sz)
      s("abstract")
      fresh()
    }
    if named and has(s("acknowledgements")){
      major([Acknowledgements])
      s("acknowledgements")
      fresh()
    }
    let toc=actual-body.any(x=>level(x)>0) or ("abstract","bibliography","appendix","acknowledgements","dedication","abbreviations","acronyms","symbols").any(k=>has(s(k)))
    if toc{
      major([Table of Contents],listed:false)
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        v(sz/2)
        show outline.entry.where(level:1):it=>{
          let h=it.element
          let title = if h.supplement==[Chapter]{
            [CHAPTER #counter(heading).at(h.location()).first(): #upper(h.body)]
          }else if h.supplement==[Appendix]{
            [APPENDIX#if h.numbering!=none{[ #numbering(h.numbering,..counter(heading).at(h.location()))]}: #upper(h.body)]
          }else{h.body}
          block(above:.5em,below:0pt,link(h.location(),it.indented(none,[#title #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
        }
        outline(title:none,target:heading.where(outlined:true),depth:4,indent:.25in)
      }
      fresh()
    }
    context{
      for (kind,caption) in ((table,[List of Tables]),(image,[List of Figures])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          major(caption)
          {
            set par(first-line-indent:0pt,leading:single,spacing:single+3pt)
            v(sz/2)
            outline(title:none,target:figure.where(kind:kind,outlined:true))
          }
          fresh()
        }
      }
    }
    for (k,heading-title) in (("abbreviations",[List of Abbreviations]),("acronyms",[List of Acronyms]),("symbols",[List of Symbols])){
      if has(s(k)){major(heading-title);single-lines(s(k));fresh()}
    }
    if named and has(s("dedication")){
      major([Dedication],listed:false)
      s("dedication")
      fresh()
    }
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    fresh()
    set table(align:left+top,inset:(x:5pt,y:4pt))
    show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set figure(numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show figure.caption:set align(left)
    show figure.caption:set block(width:100%,sticky:true)
    show figure:set block(above:lead,below:lead)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:sz - 2pt)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    show list:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    counter(heading).update(0)
    if has(s("body")){
      set heading(numbering:"1.1",supplement:[Section],outlined:true)
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show heading:set text(size:sz,weight:"bold")
      show heading.where(level:1):h=>{
        fresh()
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
          #text(weight:"regular",[CHAPTER #counter(heading).at(h.location()).first(): #upper(h.body)])
        ]))
      }
      show heading.where(level:3):set text(style:"italic")
      for x in actual-body{
        if level(x)==1{
          set heading(numbering:"1",supplement:[Chapter])
          x
        }else{x}
      }
    }
    if has(s("bibliography")){
      fresh()
      major([References])
      render-bib(s("bibliography"),size:sz,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      let parts=seq(s("appendix"))
      let n=parts.filter(x=>level(x)==1).len()
      counter(heading).update(0)
      set heading(numbering:if n>1{"A.1"}else{"1"},supplement:[Appendix section],outlined:true)
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show heading.where(level:1):h=>{
        fresh()
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
          #text(size:sz,weight:"regular",[APPENDIX#if n>1{[ #numbering("A",counter(heading).at(h.location()).first())]}: #upper(h.body)])
        ]))
      }
      if n==0{fresh();major([Appendix])}
      for x in parts{
        if level(x)==1{
          set heading(numbering:if n>1{"A"}else{none},supplement:[Appendix])
          x
        }else{x}
      }
    }
  }
}
