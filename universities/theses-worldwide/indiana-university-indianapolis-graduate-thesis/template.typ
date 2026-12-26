#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,[],[ ],"",())
  let named=not m("is_blind",d:false)
  let author=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let degree=if m("degree")=="Other degree"{m("other_degree")}else{m("degree",d:"Doctor of Philosophy")}
  let phd=m("degree")=="Doctor of Philosophy" or (m("degree")=="Other degree" and m("degree_level")=="doctoral")
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("line_spacing",d:"2")=="2"{sz*1.3}else{sz*.725}
  let lh=sz+lead
  let compact=sz*.15
  let justified=m("justification")=="justify"
  let part=m("document_part",d:"complete")
  let committee=if named{
    (m("chair"),)+m("committee").split(regex(";\\s*")).filter(present)
  }else{()}
  let committee=committee.filter(present)
  let real=("abstract","dedication","acknowledgements","preface","abbreviations","pictures","body","appendix","bibliography","vita").any(k=>present(s(k)))
  let seq(c)=if c==none{()}else if c.has("children"){c.children}else{(c,)}
  let toc=seq(s("body")).any(x=>x!=none and x.func() in (heading,figure)) or ("abbreviations","pictures","appendix","bibliography","vita").any(k=>present(s(k)))
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if present(m("title")){m("title")}else{"Thesis"},author:if present(author){(author,)}else{()})
  set page(paper:"us-letter",margin:(left:1.25in,right:1.25in,top:1in,bottom:1in),numbering:none,footer:none,footer-descent:21.4pt)
  set text(font:if m("font_family")=="sans"{latin-sans}else{latin-serif},size:sz,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:justified)
  let fresh()=pagebreak(weak:true)
  let folio(style)=context align(center,text(size:sz,counter(page).display(style)))
  let heading-front(label,listed:false)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(weight:"regular",it.body)))
    heading(label)
  }
  let prose(c)={
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justified)
    c
  }
  let committee-list(signed:false)=if committee.len()>0{
    for n in committee{
      block(width:100%,above:if signed{lh}else{lead},below:lead,{
        align(right,block(width:3.15in,{
          set align(center)
          set par(leading:compact,spacing:compact,justify:false)
          if signed{line(length:100%,stroke:.6pt);v(4pt)}
          n
        }))
      })
    }
  }
  let acceptance(signed:false)={
    align(center,{
      set par(leading:compact,spacing:compact,justify:false)
      [Accepted by the Graduate Faculty of Indiana University, in partial]
      linebreak()
      [fulfillment of the requirements for the degree of #degree.]
    })
    if named and committee.len()>0{v(lh);if phd{[Doctoral Committee]}else{[Master’s Thesis Committee]};parbreak()}
    committee-list(signed:signed)
    if phd and named and present(m("defense_date")){v(lh/2);m("defense_date")}
  }
  let abstract(signed:false)={
    if present(author){align(center,author);parbreak()}
    if present(m("title")){align(center,upper(m("title")));v(lh)}
    if present(s("abstract")){prose(s("abstract"))}
    committee-list(signed:signed)
  }
  if part=="signed acceptance"{
    acceptance(signed:true)
  }else if part=="signed abstract"{
    abstract(signed:phd)
  }else{
    align(center,{
      set par(justify:false,leading:lead,spacing:lead)
      if present(m("title")){upper(m("title"))}
      if present(author){v(1fr);author}
      v(1fr)
      {
        set par(leading:compact,spacing:compact)
        [Submitted to the faculty of the Indianapolis Graduate School]
        linebreak()
        [in partial fulfillment of the requirements]
        linebreak()
        [for the degree]
        linebreak()
        degree
        if present(m("program")){linebreak();m("program")}
        linebreak()
        [Indiana University]
      }
      if present(m("award_date")){v(2*lh);m("award_date")}
      v(.32in)
    })
    if real{
      set page(numbering:"i",footer:folio("i"))
      fresh()
      acceptance()
      if present(m("copyright_year")) and named{
        fresh()
        align(center,{
          v(1fr)
          [© #m("copyright_year")]
          if present(author){parbreak();author}
          v(1fr)
        })
      }
      for (k,label) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENT]),("preface",[PREFACE])){
        if present(s(k)) and (k=="preface" or named){
          fresh()
          heading-front(label)
          prose(s(k))
        }
      }
      if present(s("abstract")){
        fresh()
        abstract()
      }
      if toc{
        fresh()
        heading-front([TABLE OF CONTENTS])
        {
          set par(leading:compact,spacing:compact,first-line-indent:0pt,justify:false)
          show outline.entry:it=>if it.element.func()==heading and it.element.body==[CURRICULUM VITAE]{
            link(it.element.location(),it.body())
          }else if it.level==1 and it.element.numbering!=none{
            link(it.element.location(),it.indented(upper(it.prefix()),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else{it}
          outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
        }
      }
      context{
        for (kind,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
          if query(figure.where(kind:kind,outlined:true)).len()>0{
            fresh()
            heading-front(label,listed:true)
            set par(leading:compact,spacing:compact,first-line-indent:0pt,justify:false)
            outline(title:none,target:figure.where(kind:kind,outlined:true))
          }
        }
      }
      if present(s("pictures")){
        fresh()
        heading-front([LIST OF PICTURES],listed:true)
        s("pictures")
      }
      if present(s("abbreviations")){
        fresh()
        heading-front([LIST OF ABBREVIATIONS],listed:true)
        s("abbreviations")
      }
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:justified)
      show heading:set text(size:sz,weight:"regular")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show heading:set block(sticky:true,above:lead+lh/2,below:lead)
      show heading.where(level:2):set align(center)
      show heading.where(level:3):set align(left)
      show heading.where(level:4):set text(style:"italic")
      show quote.where(block:true):it=>pad(left:.5in,{
        set par(first-line-indent:0pt,leading:compact,spacing:compact)
        it
      })
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      set table(align:left+top,inset:(x:5pt,y:4pt))
      show table.cell:set par(first-line-indent:0pt,leading:compact,spacing:compact)
      set figure(gap:7pt)
      show figure:set block(above:lead,below:lead)
      show figure.caption:set par(first-line-indent:0pt,leading:compact,spacing:compact,justify:false)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure(numbering:n=>[#counter(heading).get().first().#n])
      show figure.where(kind:image):set figure(numbering:n=>[#counter(heading).get().first().#n])
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      let chapter(it)={
        fresh()
        reset()
        block(width:100%,sticky:true,above:0pt,below:lead,align(center,{
          upper(counter(heading).display(it.numbering))
          linebreak()
          upper(it.body)
        }))
      }
      counter(heading).update(0)
      if present(s("body")){
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())},supplement:[Chapter],outlined:true)
        show heading.where(level:1):it=>chapter(it)
        s("body")
      }
      if present(s("appendix")){
        fresh()
        reset()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix],outlined:true)
        let entries=if s("appendix").has("children"){s("appendix").children}else{(s("appendix"),)}
        let multiple=entries.filter(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1).len()>1
        if multiple{
          v(2.25in)
          heading-front([APPENDICES],listed:true)
          fresh()
        }
        show heading.where(level:1):it=>{
          if multiple{
            fresh()
            reset()
            v(1.9in)
            block(width:100%,align(center,{
              upper(counter(heading).display(it.numbering))
              linebreak()
              upper(it.body)
            }))
            fresh()
          }else{chapter(it)}
        }
        set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
        set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
        s("appendix")
      }
      if present(s("bibliography")){
        fresh()
        heading-front([REFERENCES CITED],listed:true)
        set par(first-line-indent:0pt,leading:compact,spacing:lh,justify:justified)
        render-bib(s("bibliography"),size:sz,leading:compact,entry-spacing:lh,hanging-indent:.5in)
      }
      if named and present(s("vita")){
        set page(numbering:none,footer:none)
        fresh()
        heading-front([CURRICULUM VITAE],listed:true)
        if present(author){align(center,author);parbreak()}
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        s("vita")
      }
    }
  }
}
