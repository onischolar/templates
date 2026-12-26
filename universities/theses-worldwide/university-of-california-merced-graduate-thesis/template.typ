#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let genre=m("genre",d:"Dissertation")
  let degree=if has(m("degree")){m("degree")}else if genre=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"}
  let chair=if named{m("chair")}else{""}
  let members=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let year=m("year")
  let program=m("program")
  let fs=int(m("body_size",d:"12 pt").split(" ").first())*1pt
  let lead=1.3*fs
  let single=.15*fs
  let pitch=2.3*fs
  let bychapter=m("figure_numbers",d:"By chapter")=="By chapter"
  let app-mode=state("merced-appendix",false)
  let fig-num(n)={
    let ch=counter(heading).get().first()
    if not bychapter{str(n)}
    else if app-mode.get(){numbering("A.1",calc.max(ch,1),n)}
    else if ch==0{str(n)}
    else{numbering("1.1",ch,n)}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:6pt),align(left,[Table #fig-num(counter(figure.where(kind:table)).get().first()) (Continued)]))
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(person){(person,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let raw(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(raw).join("")}else{""}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let active=("copyright-notices","dedication","acknowledgements","vita","field-of-study","publications","abstract","body","bibliography","appendix","endnotes").any(k=>has(s(k)))
  align(center,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    [UNIVERSITY OF CALIFORNIA,]
    linebreak()
    [MERCED]
    if has(title){v(41.4pt);title}
    v(27.6pt)
    upper(genre)
    v(27.6pt)
    [submitted in partial satisfaction of the requirements]
    linebreak()
    [for the degree of]
    v(27.6pt)
    upper(degree)
    if has(program){v(13.8pt);[in #program]}
    if has(person){v(41.4pt);[by];v(27.6pt);person}
    if has(chair) or members.len()>0{
      v(55.2pt)
      align(right,{
        [#genre Committee:]
        if has(chair){linebreak();[#chair.replace(regex(", Chair$"),""), Chair]}
        for n in members{linebreak();n}
      })
    }
    if has(year){v(55.2pt);year}
  })
  let major(x,listed:true,after:lead)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Front matter])
    show heading:h=>block(width:100%,above:0pt,below:after,sticky:true,align(center,text(size:14pt,weight:"bold",h.body)))
    heading(x)
  }
  let body=seq(s("body"))
  if active{
    if named and (has(person) or has(s("copyright-notices"))){
      fresh()
      align(center,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        v(1fr)
        if has(s("copyright-notices")){s("copyright-notices")}
        if has(person){[#sym.copyright #year #person]}
        v(85pt)
      })
    }
    fresh()
    set page(numbering:"i",footer:folio("i"),footer-descent:7pt)
    counter(page).update(2)
    fresh()
    if named and has(s("dedication")){
      major([DEDICATION],listed:false,after:41.4pt)
      align(center,s("dedication"))
      fresh()
    }
    let listing(target,lists:false)={
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      show outline.entry:e=>block(above:if lists{lead}else{13.7pt},below:0pt,link(e.element.location(),e.indented(
        if lists{[#e.prefix():]}else if e.element.supplement==[Chapter]{[CHAPTER #e.prefix():]}else if e.element.supplement==[Appendix]{[APPENDIX #e.prefix():]}else{e.prefix()},
        [#if not lists and e.level==1 and e.element.supplement==[Section] and e.element.numbering==none{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.12em)) #e.page()]
      )))
      align(right,[Page])
      outline(title:none,target:target,indent:36pt)
    }
    if body.any(x=>lev(x)>0) or ("acknowledgements","abstract","vita","field-of-study","publications","bibliography","appendix").any(k=>has(s(k))){
      major([TABLE OF CONTENTS],listed:false,after:17pt)
      listing(heading.where(outlined:true))
      fresh()
    }
    context{
      if query(figure.where(kind:image,outlined:true)).len()>0{
        major([LIST OF FIGURES],after:17pt)
        listing(figure.where(kind:image,outlined:true),lists:true)
        fresh()
      }
      if query(figure.where(kind:table,outlined:true)).len()>0{
        major([LIST OF TABLES],after:17pt)
        listing(figure.where(kind:table,outlined:true),lists:true)
        fresh()
      }
    }
    if named and has(s("acknowledgements")){
      major([ACKNOWLEDGMENTS],after:pitch)
      s("acknowledgements")
      fresh()
    }
    if named and (has(s("vita")) or has(s("field-of-study")) or has(s("publications"))){
      major([VITA],after:17pt)
      if has(person){align(center,person)}
      v(pitch)
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if has(s("vita")){s("vita")}
        if has(s("field-of-study")){
          v(pitch)
          [FIELD OF STUDY]
          linebreak()
          s("field-of-study")
        }
        if has(s("publications")){
          v(pitch)
          [PUBLICATIONS]
          linebreak()
          s("publications")
        }
      }
      fresh()
    }
    if has(s("abstract")){
      major([ABSTRACT OF THE #upper(genre)],after:17pt)
      align(center,{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        if has(title){title;linebreak()}
        if has(person){[by];linebreak();person;linebreak()}
        [#degree#if has(program){[ in #program]}]
        linebreak()
        [University of California, Merced#if has(year){[, #year]}]
        if has(chair){linebreak();[#chair.replace(regex(", Chair$"),""), Chair]}
      })
      v(pitch)
      s("abstract")
      fresh()
    }
    if body.len()>0 or ("bibliography","appendix","endnotes").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:none,supplement:[Section],outlined:true)
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set text(size:fs,weight:"bold")
      show heading:set block(above:lead+12pt,below:lead,sticky:true)
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:pitch,sticky:true,align(center,text(size:14pt,weight:"bold",{
        if h.numbering==none{upper(h.body)}else{[CHAPTER #numbering("1",counter(heading).at(h.location()).first()): #h.body]}
      })))
      show figure:set block(above:lead,below:lead)
      set figure(numbering:n=>fig-num(n),gap:9pt)
      set math.equation(numbering:n=>[(#fig-num(n))])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(if c.kind==table{left}else{center},{
        set text(size:11pt,style:"italic")
        set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
        [#c.supplement #c.counter.display(c.numbering): #c.body]
      }))
      set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt)
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      show footnote.entry:set text(size:calc.max(fs,10pt))
      show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      for item in body{
        if lev(item)==1{
          fresh()
          if bychapter{reset()}
          let introductory=lower(raw(item.body))=="introduction"
          set heading(numbering:if introductory{none}else{"1"},supplement:if introductory{[Section]}else{[Chapter]})
          item
        }else{item}
      }
      if has(s("bibliography")){
        fresh()
        major([REFERENCES],after:lead)
        render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        app-mode.update(true)
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let divider(h)=block(width:100%,above:0pt,below:pitch,sticky:true,align(center,text(size:14pt,weight:"bold",[
          APPENDIX #numbering("A",counter(heading).at(h.location()).first()): #h.body
        ])))
        if not app.any(x=>lev(x)==1){
          set heading(numbering:"A",supplement:[Appendix])
          show heading.where(level:1):divider
          heading([Supplementary material])
          if bychapter{reset()}
        }
        for item in app{
          if lev(item)==1{
            fresh()
            if bychapter{reset()}
            set heading(numbering:"A",supplement:[Appendix])
            show heading.where(level:1):divider
            item
          }else{item}
        }
      }
      if has(s("endnotes")){fresh();major([NOTES]);s("endnotes")}
    }
  }
}
