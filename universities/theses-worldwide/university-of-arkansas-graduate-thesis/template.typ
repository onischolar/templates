#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(none,"(Cont.)","(Cont.)"),repeat-caption:true)
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let student=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let degree=m("degree",d:"Doctor of Philosophy")
  let doctoral=degree in ("Doctor of Philosophy","Doctor of Education","Other doctoral degree")
  let title=m("title")
  let registered=if degree in ("Other doctoral degree","Other master's degree"){m("other_degree")}else{degree}
  let discipline=m("discipline")
  let genre=if doctoral{"dissertation"}else{"thesis"}
  let genre-cap=if doctoral{"Dissertation"}else{"Thesis"}
  let sans=m("typeface",d:"serif 12pt")=="sans-serif 10pt"
  let sz=if sans{10pt}else{12pt}
  let family=if sans{latin-sans}else{latin-serif}
  let pitch=2.3*sz
  let lead=pitch - sz
  let single=.15*sz
  let sp=sz+single
  let toc-lead=.74*sz
  let fresh()=pagebreak(weak:true)
  let seq(c)=if c==none{()}else if c.has("children"){c.children}else{(c,)}
  let level(h)=if h!=none and h.func()==heading{h.fields().at("depth",default:1)}else{0}
  let style=m("heading_style",d:"I / A / 1 / a")
  let num=if style=="Unnumbered"{none}else if style=="Decimal"{"1.1"}else{
    (..a)=>{
      let v=a.pos()
      numbering(if v.len()==1{"I."}else if v.len()==2{"A."}else if v.len()==3{"1."}else{"a."},v.last())
    }
  }
  let members=private("committee").split(regex(";\\s*")).filter(has).map(v=>(name:v,role:"Committee Member"))
  let ex=private("ex_officio").split(regex(";\\s*")).filter(has).map(v=>(name:v,role:"Ex-Officio Member"))
  let committee=members+ex
  let advisor=private("advisor")
  let degrees=private("previous_degrees").split(regex(";\\s*")).filter(has)
  let date=m("graduation_date")
  set document(title:if has(title){title}else{"Thesis"},author:if has(student){(student,)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,footer-descent:6pt,header-ascent:6pt)
  set text(font:family,size:sz,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let major(h,list:false,kind:[Front matter])={
    set heading(numbering:none,outlined:list,bookmarked:true,supplement:kind)
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(h)
  }
  let signature(n,role)=block(width:100%,{
    v(2*sp)
    line(length:100%,stroke:.5pt)
    v(3pt)
    n
    linebreak()
    role
  })
  let full=has(student) or ("abstract","body","bibliography","appendix","acknowledgements","dedication","vita","index","list-of-published-papers").any(k=>has(s(k)))
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(center,{
      if has(title){title}
      v(2*sp)
      [A #genre submitted in partial fulfillment]
      linebreak()
      [of the requirements for the degree of]
      linebreak()
      [#registered#if has(discipline){[ in #discipline]}]
      if has(student){
        v(3*sp)
        [by]
        v(3*sp)
        student
        for d in degrees{
          let a=d.split(regex("\\s*\\|\\s*"))
          linebreak()
          a.first()
          if a.len()>1{linebreak();a.slice(1).join(" | ")}
        }
      }
      if has(date){v(4*sp);date;linebreak()}else{v(3*sp)}
      [University of Arkansas]
    })
    if full and named and (has(advisor) or committee.len()>0){
      v(2*sp)
      [This #genre is approved for recommendation to the Graduate Council.]
      if has(advisor){
        block(width:47%,signature(advisor,genre-cap+" Director"))
      }
      if committee.len()>0{
        grid(columns:(1fr,1fr),column-gutter:24pt,align:left+top,
          ..committee.map(c=>signature(c.name,c.role)))
      }
    }
  }
  if full{
    if has(s("abstract")){
      fresh()
      major([Abstract])
      s("abstract")
    }
    if named and m("copyright",d:false) and has(private("copyright_year")) and has(student){
      fresh()
      align(horizon+center,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        [©#private("copyright_year") by #student]
        linebreak()
        [All Rights Reserved]
      })
    }
    for (k,h) in (("acknowledgements",[Acknowledgments]),("dedication",[Dedication])){
      if named and has(s(k)){fresh();major(h);s(k)}
    }
    let body=seq(s("body"))
    if body.any(x=>level(x)>0) or has(s("bibliography")) or has(s("appendix")){
      fresh()
      major([Table of Contents])
      {
        set par(first-line-indent:0pt,leading:toc-lead,spacing:toc-lead)
        show outline.entry:it=>block(
          above:if it.level==1{toc-lead+.5*sp}else{toc-lead},
          below:toc-lead,
          link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        )
        outline(title:none,target:heading.where(outlined:true),indent:.3in)
      }
    }
    context{
      let lists=m("lists",d:"Automatic")
      for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
        let count=query(figure.where(kind:k,outlined:true)).len()
        if lists!="None" and (count>3 or lists=="All available" and count>0){
          fresh()
          major(h)
          {
            set par(first-line-indent:0pt,leading:toc-lead,spacing:toc-lead)
            outline(title:none,target:figure.where(kind:k,outlined:true))
          }
        }
      }
    }
    if has(s("list-of-published-papers")){fresh();major([List of Published Papers]);s("list-of-published-papers")}
    if ("body","bibliography","appendix","index","vita").any(k=>has(s(k))){
      let pos=m("page_number_position",d:"Bottom center")
      let folio(where)=context align(where,counter(page).display("1"))
      set page(numbering:"1",header:if pos=="Top right"{folio(right)}else{none},footer:if pos=="Top right"{none}else{folio(if pos=="Bottom right"{right}else{center})})
      counter(page).update(1)
      fresh()
      set heading(numbering:num,outlined:true,supplement:[Section])
      show heading:set text(size:sz,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(above:lead+pitch/2,below:lead,sticky:true)
      show figure:set block(above:lead,below:lead)
      set figure(numbering:"1",gap:7pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set align(left)
      show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
      show figure.caption:set block(width:100%,sticky:true)
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
      set table(align:left+top,inset:(x:5pt,y:4pt))
      show footnote.entry:set text(size:sz)
      show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      counter(heading).update(0)
      if has(s("body")){s("body")}
      if has(s("bibliography")){
        fresh()
        major(m("references_title",d:"References"),list:true,kind:[End matter])
        render-bib(s("bibliography"),size:sz,leading:single,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        let ap=seq(s("appendix"))
        let n=ap.filter(x=>level(x)==1).len()
        fresh()
        counter(heading).update(0)
        set heading(numbering:if n>1{"A.1"}else{none},supplement:[Appendix])
        if n==0{major([Appendix],list:true,kind:[Appendix])}
        for it in ap{
          if level(it)==1{
            fresh()
            show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:lead,
              [Appendix#if n>1{[ #numbering("A",counter(heading).at(h.location()).first())]} #h.body])
            it
          }else{it}
        }
      }
      if has(s("index")){fresh();major([Index],list:true,kind:[End matter]);s("index")}
      if named and has(s("vita")){
        fresh()
        major([Vitae],list:true,kind:[End matter])
        set par(leading:single,spacing:single)
        s("vita")
      }
    }
  }
}
