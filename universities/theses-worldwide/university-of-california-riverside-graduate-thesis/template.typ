#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let degree=m("degree",d:"Doctor of Philosophy")
  let doctoral=degree=="Doctor of Philosophy"
  let genre=if doctoral{"Dissertation"}else{"Thesis"}
  let program=m("program")
  let title=m("title")
  let date=m("date")
  let chair=private("advisor")
  let members=private("committee").split(regex(";\\s*")).filter(has)
  let sz=int(m("font_size",d:"12"))*1pt
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let single=.2*sz
  let lead=sz*1.3
  let pitch=2.3*sz
  let margins=(top:108pt,left:108pt,right:72pt,bottom:72pt)
  let fresh()=pagebreak(weak:true)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(c)=if c==none{()}else if c.has("children"){c.children}else{(c,)}
  let lev(h)=if h.func()==heading{h.fields().at("depth",default:1)}else{0}
  let numbered=m("heading_style",d:"Numbered chapters")=="Numbered chapters"
  let by-chapter=m("figure_numbering",d:"Continuous")=="By chapter" and numbered
  let chapter-numbers(..ns)={
    let values=ns.pos()
    if values.len()==1{[Chapter #values.first():]}else{numbering("1.1",..values)}
  }
  let appendix-numbers(..ns)={
    let values=ns.pos()
    if values.len()==1{[Appendix #numbering("A",values.first()):]}else{numbering("A.1",..values)}
  }
  let front-toc=m("preliminary_toc",d:false)
  let active=( "acknowledgements","dedication","abstract","preface","introduction","body","conclusion","endnotes","bibliography","appendix").any(k=>has(s(k)))
  set document(title:if has(title){title}else{"Thesis"},author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none,numbering:none)
  set text(font:family,size:sz,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let compact(x)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    x
  }
  let frontheading(x,outlined:false,kind:[Front matter])={
    set heading(numbering:none,outlined:outlined,bookmarked:true,supplement:kind)
    show heading:set text(size:sz,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading:set block(above:0pt,below:lead+pitch/2,sticky:true)
    align(center,heading(x))
  }
  {
    set par(leading:single,spacing:single,first-line-indent:0pt)
    v(26pt)
    align(center,{
      [UNIVERSITY OF CALIFORNIA]
      linebreak()
      [RIVERSIDE]
      v(36pt)
      if has(title){title}
      v(32pt)
      [A #genre submitted in partial satisfaction]
      linebreak()
      [of the requirements for the degree of]
      v(22pt)
      if has(degree){degree}
      v(12pt)
      if has(program){[in];v(12pt);program}
      if has(person){v(12pt);[by];v(12pt);person}
      if has(date){v(12pt);date}
    })
    if named and (has(chair) or members.len()>0){
      v(1fr)
      [#genre Committee:]
      block(inset:(left:36pt),{
        if has(chair){[#chair, Chairperson];linebreak()}
        for (i,mem) in members.enumerate(){mem;if i < members.len()-1{linebreak()}}
      })
      v(16pt)
    }
  }
  if active{
    let copyright=m("copyright",d:"true")=="true" and named
    if copyright{
      fresh()
      let yr=m("copyright_year")
      let year=if has(yr){yr}else if has(date){date.split(" ").last()}else{""}
      align(bottom+center,compact({
        [Copyright by]
        if has(person){linebreak();person}
        if has(year){linebreak();year}
      }))
      v(80pt)
    }
    fresh()
    compact({
      v(27pt)
      pad(left:36pt,if has(person){[The #genre of #person is approved:]}else{[Approval of the #genre]})
      let n=calc.max(3,members.len() + (if has(chair){1}else{0}))
      block(width:100%,inset:(left:72pt,right:36pt),{
        for j in range(n){
          v(29pt)
          line(length:100%,stroke:.5pt)
        }
        align(right,[Committee Chairperson])
      })
      v(80pt)
      align(center,[University of California, Riverside])
    })
    let frontpage=if copyright{4}else{3}
    set page(numbering:"i",footer:folio("i"),footer-descent:20pt)
    counter(page).update(frontpage)
    fresh()
    for (k,heading-text) in (("acknowledgements",[Acknowledgments]),("dedication",[Dedication])){
      if named and has(s(k)){
        frontheading(heading-text,outlined:front-toc)
        s(k)
        fresh()
      }
    }
    if has(s("abstract")){
      v(56pt)
      frontheading([ABSTRACT OF THE #upper(genre)],outlined:front-toc)
      align(center,compact({
        if has(title){title}
        if has(person){v(18pt);[by];v(12pt);person}
        v(12pt)
        [#degree#if has(program){[, Graduate Program in #program]}]
        linebreak()
        [University of California, Riverside#if has(date){[, #date]}]
        if has(chair){linebreak();[#chair, Chairperson]}
      }))
      v(24pt)
      s("abstract")
      fresh()
    }
    let toc-style(x)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:it=>block(above:sz+2*single,below:single,link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
      x
    }
    if seq(s("body")).any(x=>lev(x)>0) or ("introduction","conclusion","bibliography","appendix").any(k=>has(s(k))){
      v(60pt)
      frontheading([Table of Contents])
      toc-style(outline(title:none,target:heading.where(outlined:true),indent:.5in))
      fresh()
    }
    context{
      for (kind,h) in ((table,[List of Tables]),(image,[List of Figures])){
        if query(figure.where(kind:kind,outlined:true)).len()>1{
          v(60pt)
          frontheading(h,outlined:front-toc)
          toc-style(outline(title:none,target:figure.where(kind:kind,outlined:true),indent:.5in))
          fresh()
        }
      }
    }
    if has(s("preface")){
      frontheading([Preface],outlined:front-toc)
      s("preface")
      fresh()
    }
    if ("introduction","body","conclusion","endnotes","bibliography","appendix").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:if numbered{chapter-numbers}else{none},outlined:true,supplement:[Section])
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show heading.where(level:1):set align(center)
      show figure:set block(above:lead,below:lead)
      set figure(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{numbering("I.1",1,n)}else{numbering("1.1",c,n)}}}else{"1"},gap:7pt)
      set math.equation(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{[(I.#n)]}else{[(#numbering("1.1",c,n))]}}}else{"(1)"})
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set align(left)
      show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:set block(width:100%,sticky:true)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set table(align:left+top,inset:(x:5pt,y:4pt))
      set footnote.entry(gap:sz+single)
      show footnote.entry:set text(size:sz)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      let reset-figures()={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      if has(s("introduction")){
        frontheading([Introduction],outlined:true,kind:[Section])
        s("introduction")
        fresh()
        counter(heading).update(0)
      }
      if has(s("body")){
        for it in seq(s("body")){
          if lev(it)==1{
            fresh()
            if by-chapter{reset-figures()}
            show heading.where(level:1):h=>{
              block(width:100%,above:0pt,below:lead+pitch/2,sticky:true,align(center,h))
            }
            it
          }else{it}
        }
      }
      if has(s("conclusion")){
        fresh()
        frontheading([Conclusion],outlined:true,kind:[Section])
        if by-chapter{reset-figures()}
        {
          if by-chapter{
            set figure(numbering:n=>[C.#n])
            set math.equation(numbering:n=>[(C.#n)])
            s("conclusion")
          }else{s("conclusion")}
        }
      }
      if has(s("endnotes")){
        fresh()
        frontheading([Endnotes],outlined:true,kind:[End matter])
        compact(s("endnotes"))
      }
      if has(s("bibliography")){
        fresh()
        frontheading(m("references_title",d:"References"),outlined:true,kind:[End matter])
        render-bib(s("bibliography"),size:sz,leading:single,entry-spacing:sz+single,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        let app=seq(s("appendix"))
        let count=app.filter(x=>lev(x)==1).len()
        counter(heading).update(0)
        set heading(numbering:if count>1{appendix-numbers}else{none},supplement:[Appendix])
        set figure(numbering:if by-chapter{n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n)}else{"1"})
        set math.equation(numbering:if by-chapter{n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))]}else{"(1)"})
        if count==0{frontheading([Appendix],outlined:true,kind:[Appendix]);if by-chapter{reset-figures()}}
        for it in app{
          if lev(it)==1{
            fresh()
            if by-chapter{reset-figures()}
            show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead+pitch/2,sticky:true,align(center,h))
            if count>1{it}else{
              let tag=it.at("label",default:none)
              let updated=heading(level:1,numbering:none,outlined:true,supplement:[Appendix],[Appendix: #it.body])
              if tag==none{updated}else{[#updated#tag]}
            }
          }else{it}
        }
      }
    }
  }
}
