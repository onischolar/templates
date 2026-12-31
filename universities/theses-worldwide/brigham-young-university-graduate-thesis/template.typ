#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let genre=m("genre",d:"Thesis")
  let degree=if has(m("degree")){m("degree")}else if genre=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"}
  let dept=m("department")
  let department=if not has(dept){""}else if dept.starts-with("Department of "){dept}else{"Department of "+dept}
  let title=m("title")
  let year=if named{m("year")}else{""}
  let chair=if named{m("chair")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let numbered=m("heading_style",d:"Numbered")=="Numbered"
  let indent=if m("paragraph_style",d:"Indent")=="Indent"{.5in}else{0pt}
  let lead=if m("body_spacing",d:"Double")=="Single"{1.8pt}else if m("body_spacing")=="1.5 lines"{8.7pt}else{15.6pt}
  let gap=if indent==0pt{lead+6pt}else{lead}
  let appendix=state("byu-appendix",false)
  let fig-num(n)={
    let ch=calc.max(1,counter(heading).get().first())
    if appendix.get(){numbering("A-1",ch,n)}else if numbered{numbering("1-1",ch,n)}else{str(n)}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:6pt),[Table #fig-num(counter(figure.where(kind:table)).get().first()) (Continued)])
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(person){(person,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:"i")
  set par(leading:lead,spacing:gap,first-line-indent:(amount:indent,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let active=("abstract","acknowledgements","ai-disclosure","structure","abbreviations","body","appendix","endnotes","bibliography").any(k=>has(s(k)))
  let pyramid(t)=context{
    let words=t.split(regex("\\s+"))
    let lines=()
    let row=""
    for w in words{
      let allowed=if lines.len()==0{432pt}else{calc.max(144pt,measure(lines.last()).width - 4pt)}
      let trial=if row==""{w}else{row+" "+w}
      if row!="" and measure(trial).width>allowed{
        lines.push(row)
        row=w
      }else{row=trial}
    }
    if has(row){lines.push(row)}
    lines.join(linebreak())
  }
  let major(x,printed:true,listed:true,after:30pt)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Front matter])
    show heading:h=>if printed{
      block(width:100%,above:0pt,below:after,sticky:true,align(center,text(size:12pt,weight:"regular",h.body)))
    }
    heading(x)
  }
  major([Title Page],printed:false)
  align(center,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(title){
      {set par(leading:15.6pt,spacing:15.6pt);pyramid(title)}
    }
    if has(person){v(1fr);person}
    if active{v(1fr)}else{v(36pt)}
    [A #lower(genre) submitted to the faculty of]
    linebreak()
    [Brigham Young University]
    linebreak()
    [in partial fulfillment of the requirements for the degree of]
    v(15.6pt)
    degree
    if has(chair) or committee.len()>0{
      v(1fr)
      if has(chair){
        [#chair.replace(regex(", Chair$"),""), Chair]
        if committee.len()>0{linebreak()}
      }
      committee.join(linebreak())
    }
    if has(department){
      v(1fr)
      {set par(leading:15.6pt,spacing:15.6pt);department;linebreak();[Brigham Young University]}
    }
    if has(person) and has(year){
      v(1fr)
      {set par(leading:15.6pt,spacing:15.6pt);[Copyright © #year #person];linebreak();[All Rights Reserved]}
    }
  })
  let body=seq(s("body"))
  if active{
    if has(s("abstract")){
      fresh()
      major([ABSTRACT],after:15.6pt)
      align(center,{
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        if has(title){pyramid(title);v(13.8pt)}
        if has(person){person;linebreak()}
        if has(department){[#department, BYU];linebreak()}
        degree
      })
      v(13.8pt)
      {
        set par(leading:1.8pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true))
        block(width:100%,inset:(left:24pt,right:24pt),s("abstract"))
      }
      if has(m("keywords",d:())){
        v(1fr)
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
        block(width:100%,inset:(left:24pt,right:24pt),[Keywords: #m("keywords")])
        v(4pt)
      }
    }
    if named and has(s("acknowledgements")){
      fresh()
      major([ACKNOWLEDGMENTS],after:27.6pt)
      set par(leading:15.6pt,spacing:15.6pt)
      block(width:100%,inset:(left:24pt,right:24pt),s("acknowledgements"))
    }
    if body.any(x=>lev(x)>0) or has(s("abstract")) or (named and has(s("acknowledgements"))) or ("ai-disclosure","structure","abbreviations").any(k=>has(s(k))) or has(s("bibliography")) or has(s("appendix")){
      fresh()
      set page(footer:folio("i"),footer-descent:21pt)
      major([TABLE OF CONTENTS],listed:false,after:55.6pt)
      let listing(target,lists:false)={
        set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        show outline.entry:e=>block(above:if lists{15.6pt}else{8.7pt},below:0pt,
          link(e.element.location(),e.indented(if lists{[#e.prefix():]}else if e.element.func()==heading and e.element.supplement==[Appendix]{[Appendix #e.prefix().]}else{e.prefix()},[#e.body() #box(width:1fr,repeat([.],gap:.12em)) #e.page()])))
        outline(title:none,target:target,indent:12pt)
      }
      listing(heading.where(outlined:true))
      context{
        if query(figure.where(kind:image,outlined:true)).len()>0{
          fresh()
          major([LIST OF FIGURES],after:44pt)
          listing(figure.where(kind:image,outlined:true),lists:true)
        }
        if query(figure.where(kind:table,outlined:true)).len()>0{
          fresh()
          major([LIST OF TABLES],after:44pt)
          listing(figure.where(kind:table,outlined:true),lists:true)
        }
      }
    }
    for (k,h) in (("ai-disclosure",[STATEMENT ON THE USE OF AI]),("structure",[DESCRIPTION OF THE STRUCTURE]),("abbreviations",[NOMENCLATURE])){
      if has(s(k)){
        fresh()
        set page(footer:folio("i"),footer-descent:21pt)
        major(h)
        s(k)
      }
    }
    if body.len()>0 or has(s("bibliography")) or has(s("appendix")) or has(s("endnotes")){
      set page(footer:folio("1"),numbering:"1",footer-descent:21pt)
      counter(page).update(1)
      fresh()
      set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(above:lead+12pt,below:lead,sticky:true)
      show figure:set block(above:lead,below:lead)
      set figure(numbering:n=>fig-num(n),gap:8pt)
      set math.equation(numbering:n=>[(#fig-num(n))])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,[
        #c.supplement #c.counter.display(c.numbering): #c.body
      ]))
      set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt)
      show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      for item in body{
        if lev(item)==1{
          fresh()
          if numbered{reset()}
        }
        item
      }
      if has(s("bibliography")){
        fresh()
        major([References],after:lead)
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        appendix.update(true)
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let app-title(h)=block(width:100%,above:lead,below:lead,sticky:true,align(left,text(weight:"bold",[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])))
        if not app.any(i=>lev(i)==1){
          set heading(numbering:"A",supplement:[Appendix])
          show heading.where(level:1):app-title
          heading([Supplementary material])
          reset()
        }
        for item in app{
          if lev(item)==1{
            fresh()
            reset()
            set heading(numbering:"A",supplement:[Appendix])
            show heading.where(level:1):app-title
            item
          }else if lev(item)>1{
            set heading(numbering:"A.1",supplement:[Appendix section])
            item
          }else{item}
        }
      }
      if has(s("endnotes")){
        fresh()
        major([Notes],after:lead)
        s("endnotes")
      }
    }
  }
}
