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
  let title=m("title")
  let genre=m("degree_type",d:"Dissertation")
  let degree=m("degree",d:"Doctor of Philosophy")
  let school=m("school")
  let department=m("department")
  let date=m("date")
  let spaced=m("paragraph_style",d:"Indent")=="Space"
  let numbered=m("heading_style",d:"Numbered")=="Numbered"
  let by-chapter=m("figure_numbering",d:"Continuous")=="By chapter" and numbered
  let fonts=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let fresh()=pagebreak(weak:true)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let level(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let active=("abstract","acknowledgements","dedication","preface","body","bibliography","appendix").any(k=>has(s(k)))
  set document(title:if has(title){title}else{"Thesis"},author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,footer-descent:24pt)
  set text(font:fonts,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:if spaced{18pt}else{12pt},first-line-indent:if spaced{0pt}else{(amount:18pt,all:true)},justify:false)
  show link:set text(fill:black)
  {
    set par(leading:12pt,spacing:12pt,first-line-indent:0pt)
    align(center,{
      v(84pt)
      if has(title){text(size:14.4pt,weight:"bold",title.replace(regex("\\.$"),""))}
      if has(person){
        v(1fr)
        [by]
        v(1fr)
        text(weight:"bold",person)
      }
      v(1.45fr)
      [A #genre]
      linebreak()
      [Submitted to the University at Albany, State University of New York]
      linebreak()
      [In Partial Fulfillment of]
      linebreak()
      [the Requirements for the Degree of]
      linebreak()
      degree
      v(1.5fr)
      if has(school){school;linebreak()}
      if has(department){department;linebreak()}
      if has(date){date}
      v(35pt)
    })
  }
  let major(x,outlined:true,kind:[Front matter])={
    set heading(numbering:none,outlined:outlined,bookmarked:true,supplement:kind)
    show heading:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    show heading:set block(above:0pt,below:21.6pt,sticky:true)
    show heading:set text(size:14.4pt,weight:"regular")
    align(center,heading(smallcaps(x)))
  }
  let front(k,x)=if has(s(k)){
    major(x)
    {
      set par(first-line-indent:0pt,spacing:18pt)
      s(k)
    }
    fresh()
  }
  let compact-list(x)={
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    show outline.entry:it=>block(above:18pt,below:12pt,link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
    x
  }
  if active{
    if ("abstract","acknowledgements","dedication","preface").any(k=>has(s(k))) or (m("contents",d:true) and (seq(s("body")).any(x=>level(x)>0) or has(s("appendix")) or has(s("bibliography")))){
      set page(numbering:"i",footer:folio("i"))
      counter(page).update(2)
      fresh()
      front("abstract",[Abstract])
      if named{front("acknowledgements",[Acknowledgements]);front("dedication",[Dedication])}
      if m("contents",d:true) and (seq(s("body")).any(x=>level(x)>0) or has(s("appendix")) or has(s("bibliography"))){
        major([Table of Contents])
        compact-list(outline(title:none,target:heading.where(outlined:true),indent:18pt))
        fresh()
      }
      context if m("lists",d:true){
        for (k,x) in ((table,[List of Tables]),(image,[List of Figures])){
          if query(figure.where(kind:k,outlined:true)).len()>0{
            major(x)
            compact-list(outline(title:none,target:figure.where(kind:k,outlined:true),indent:18pt))
            fresh()
          }
        }
      }
      front("preface",[Preface])
    }
    if ("body","bibliography","appendix").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:if numbered{"1.1"}else{none},outlined:true,supplement:[Section])
      show heading:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      show heading:set block(above:24pt,below:12pt,sticky:true)
      show heading:set text(size:12pt,weight:"bold")
      show heading.where(level:1):set text(size:14.4pt,weight:"regular")
      show heading.where(level:1):set align(center)
      show figure:set block(above:12pt,below:12pt)
      set figure(gap:7pt,numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{numbering("I.1",1,n)}else{numbering("1.1",c,n)}}}else{"1"})
      set math.equation(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{[(I.#n)]}else{[(#numbering("1.1",c,n))]}}}else{"(1)"})
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set block(width:100%,sticky:true)
      show figure.caption:set align(left)
      show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      show table.cell:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      set table(align:left+top,inset:(x:4pt,y:4pt))
      set footnote.entry(gap:12pt)
      show footnote.entry:set text(size:12pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show quote.where(block:true):set block(inset:(left:30pt,right:30pt))
      let reset()={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      for x in seq(s("body")){
        if level(x)==1{
          fresh()
          if by-chapter{reset()}
          show heading.where(level:1):h=>block(width:100%,above:0pt,below:21.6pt,sticky:true,align(center,smallcaps(h)))
          x
        }else{x}
      }
      if has(s("bibliography")){
        fresh()
        major(m("references_title",d:"References"),kind:[End matter])
        render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:18pt)
      }
      if has(s("appendix")){
        fresh()
        let app=seq(s("appendix"))
        let count=app.filter(x=>level(x)==1).len()
        counter(heading).update(0)
        let appendix-numbers(..ns)={
          let v=ns.pos()
          if v.len()==1{[Appendix #numbering("A",v.first()):]}else{numbering("A.1",..v)}
        }
        set heading(numbering:if count>1{appendix-numbers}else{none},supplement:[Appendix])
        set figure(numbering:if by-chapter{n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n)}else{"1"})
        set math.equation(numbering:if by-chapter{n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))]}else{"(1)"})
        if count==0{major([Appendix],kind:[Appendix]);if by-chapter{reset()}}
        for x in app{
          if level(x)==1{
            fresh()
            if by-chapter{reset()}
            show heading.where(level:1):h=>block(width:100%,above:0pt,below:21.6pt,sticky:true,align(center,smallcaps(h)))
            if count>1{x}else{
              let tag=x.at("label",default:none)
              let changed=heading(level:1,numbering:none,supplement:[Appendix],outlined:true,[Appendix: #x.body])
              if tag==none{changed}else{[#changed#tag]}
            }
          }else{x}
        }
      }
    }
  }
}
