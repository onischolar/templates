#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let size=12pt
  let font=if m("typeface")=="Arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:"i",number-align:center+bottom,footer-descent:22pt)
  set text(font:font,lang:"en",size:size,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:size*1.3,spacing:size*1.3,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:size*1.5,below:size,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show footnote.entry:set text(size:size)
  show footnote.entry:set par(leading:size*1.3,spacing:size*1.3,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:size*1.3,spacing:size*1.3,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let sub(t,b,listed:true)=if has(b){
    next()
    {
      show heading:h=>block(width:100%,above:0pt,below:size,sticky:true,align(center,h.body))
      heading(level:1,numbering:none,outlined:listed,t)
    }
    b
  }
  let present=("abstract","acknowledgements","body","appendix","bibliography","bib_manual","vita").any(k=>has(s(k)))
  let thesis=if m("document_kind")=="dissertation"{"Dissertation"}else{"Thesis"}
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:size,spacing:0pt)
    align(center,x)
  })
  let title-block()=cover({
    v(.5in)
    block(width:100%,height:1.5in,align(center+top,upper(meta.title)))
    block(width:100%,height:1.5in,align(center+top,{
      [by]
      if has(person){parbreak();person}
    }))
    set par(leading:3pt,spacing:0pt,first-line-indent:0pt)
    [A #thesis \ Submitted to the Graduate School of \ Northwestern State University of Louisiana \ In partial fulfillment of requirements for the \ #m("degree",d:"Master of Science")]
  })
  if present{
    page(paper:"us-letter",margin:0pt,numbering:none,header:none,footer:none,[])
  }
  page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer:none,{
    title-block()
    v(30pt)
    cover(m("date"))
  })
  if present{
    if named and (has(person) or has(m("advisor")) or has(m("committee"))){
      page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer:none,{
        title-block()
        v(18pt)
        cover([Approved by:])
        let sign(x)=if has(x){
          block(width:100%,{
            set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
            line(length:100%,stroke:.5pt)
            x
          })
          v(16pt)
        }
        align(right,block(width:3.4in,{
          sign(m("advisor"))
          if has(m("committee")){for member in m("committee").split(";"){sign(member)}}
          sign([#m("graduate_dean") #h(1fr) #m("approval_date") \ Dean, The Graduate School])
        }))
      })
    }
    set page(numbering:"i")
    counter(page).update(if named and (has(person) or has(m("advisor")) or has(m("committee"))){3}else{2})
    if named and has(m("copyright_year")){
      block(height:8.5in,align(center+bottom,cover([Copyright #m("copyright_year") \ #person])))
      next()
    }
    if has(s("abstract")){
      next()
      v(1in)
      {
        show heading:h=>block(width:100%,sticky:true,below:18pt,align(center,text(h.body,weight:"regular")))
        heading(level:1,numbering:none)[ABSTRACT]
      }
      cover({
        set par(leading:size*.15,spacing:size*.15,first-line-indent:0pt)
        upper(meta.title)
        v(18pt)
        if has(person){person; if has(m("prior_degree")){[ , #m("prior_degree")]}}
        parbreak()
        [#m("degree"), Northwestern State University, #m("date")]
        if has(m("major")){parbreak();[Major: #m("major")]}
        if named and has(m("advisor")){parbreak();[#thesis directed by #m("advisor")]}
        if has(m("page_count")) or has(m("abstract_words")){
          parbreak()
          if has(m("page_count")){[Pages, #m("page_count").]}
          if has(m("abstract_words")){[ Words in abstract, #m("abstract_words").]}
        }
      })
      v(18pt)
      s("abstract")
    }
    if named and has(s("acknowledgements")){sub([Acknowledgments],s("acknowledgements"))}
    if nodes(s("body")).any(x=>x.func()==heading) or has(s("appendix")){
      sub([Table of Contents],{
        set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
        show outline.entry:e=>context{
          if e.element.level==1 and e.element.numbering=="A.1"{
            link(e.element.location(),e.indented([], [Appendix #e.prefix(): #e.body() #box(width:1fr,e.fill) #e.page()]))
          }else{e}
        }
        outline(title:none,depth:4)
      },listed:false)
    }
    for (t,k) in (([List of Tables],table),([List of Figures],image)){
      context if query(figure.where(kind:k)).any(f=>f.outlined){
        sub(t,{
          set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:k))
        },listed:false)
      }
    }
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or has(s("vita")){
      next()
      set page(numbering:"1",number-align:center+bottom)
      counter(page).update(1)
    if has(s("body")){
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      s("body")
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      sub([References],{
        set par(leading:size*1.3,spacing:size*1.3,first-line-indent:0pt)
        if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:size*1.3,entry-spacing:size*1.3)}
        else{s("bib_manual")}
      })
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        next()
        block(width:100%,above:0pt,below:size,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body])))
      }
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      s("appendix")
    }
    if named and has(s("vita")){sub([Vita],s("vita"))}
    }
    page(paper:"us-letter",margin:0pt,numbering:none,header:none,footer:none,[])
  }
}
