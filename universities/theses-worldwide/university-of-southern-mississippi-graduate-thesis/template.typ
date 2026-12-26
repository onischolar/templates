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
  let layout=m("layout",d:"Humanities")
  let creative=layout=="Creative writing"
  let stem=layout=="STEM"
  let music=layout=="Music-study text"
  let degree=if has(m("degree")){m("degree")}else if genre=="Thesis"{"Master of Arts"}else{"Doctor of Philosophy"}
  let college=m("college")
  let school=m("school")
  let chair=if named{m("chair")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let year=m("year")
  let date=if has(year){m("month",d:"May")+" "+year}else{""}
  let sig=m("signed_copy",d:false) and named
  let single-notes=m("single_notes",d:false)
  let lead=15.6pt
  let small-lead=if single-notes{1.8pt}else{lead}
  let indent=if m("paragraph_indent",d:"0.5 inches")=="No indent"{0pt}else if m("paragraph_indent")=="0.25 inches"{.25in}else{.5in}
  let gap=if indent==0pt{lead+6pt}else{lead}
  let app-mode=state("usm-appendix-mode",false)
  let fig-num(n)={
    let c=calc.max(1,counter(heading).get().first())
    if app-mode.get(){
      if stem{numbering("A.1",c,n)}else{numbering("A1",c,n)}
    }else if stem{numbering("1.1",c,n)}else{str(n)}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:6pt),align(left,[Table #fig-num(counter(figure.where(kind:table)).get().first()) (Continued)]))
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(person){(person,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set par(leading:lead,spacing:gap,first-line-indent:(amount:indent,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let raw(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(raw).join("")}else{""}
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let active=("abstract","acknowledgements","dedication","schemes","musical-examples","abbreviations","introduction","body","appendix","endnotes","bibliography").any(k=>has(s(k)))
  let cover-title(t)=context{
    let lines=()
    let row=""
    for w in upper(t).split(regex("\\s+")){
      let allowed=if lines.len()==0{468pt}else{calc.max(150pt,measure(lines.last()).width - 6pt)}
      let trial=if row==""{w}else{row+" "+w}
      if row!="" and measure(trial).width>allowed{
        lines.push(row)
        row=w
      }else{row=trial}
    }
    if has(row){lines.push(row)}
    lines.join(linebreak())
  }
  align(center,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    if has(title){
      {
        set par(leading:8.7pt,spacing:8.7pt)
        cover-title(title)
      }
      v(29.9pt)
    }
    if has(person){[by];v(13.8pt);person;v(37.8pt)}
    [A #genre]
    linebreak()
    [Submitted to the Graduate School,]
    if has(college){linebreak();[the #college]}
    if has(school){linebreak();[and the #school]}
    linebreak()
    [at The University of Southern Mississippi]
    linebreak()
    [in Partial Fulfillment of the Requirements]
    linebreak()
    [for the Degree of #degree]
    if has(chair) or committee.len()>0{
      v(37.8pt)
      [Committee:]
      v(13.8pt)
      if has(chair){
        [#chair.replace(regex(", Committee Chair$"),""), Committee Chair]
        if committee.len()>0{linebreak()}
      }
      committee.join(linebreak())
    }
    v(1fr)
    if sig and (has(chair) or has(m("director")) or has(m("dean"))){
      let signer(name,role)=if has(name){
        line(length:100%,stroke:.5pt)
        linebreak()
        name
        linebreak()
        role
      }
      grid(columns:(1fr,1fr,1fr),column-gutter:8pt,align:left+top,
        signer(chair.replace(regex(", Committee Chair$"),""),[Committee Chair]),
        signer(m("director"),[Director of School]),
        signer(m("dean"),[Dean of the Graduate School]))
      v(36pt)
    }
    if has(date){date}
    v(if sig{40pt}else{10pt})
  })
  let major(x,listed:true,kind:[Front matter])={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:kind)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(above:0pt,below:lead,sticky:true)
    align(center,heading(x))
  }
  let body=seq(s("body"))
  let intro=seq(s("introduction"))
  let first-head=body.position(x=>lev(x)==1)
  let native-intro=false
  if creative and intro.len()==0 and first-head!=none and lower(raw(body.at(first-head).body))=="introduction"{
    let next=body.slice(first-head+1).position(x=>lev(x)==1)
    let split=if next==none{body.len()}else{first-head+1+next}
    intro=body.slice(0,split)
    body=body.slice(split)
    native-intro=true
  }
  let render-refs(x,kind:[End matter])={
    {
      set heading(numbering:none,outlined:true,supplement:kind)
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:12pt,weight:"regular",h.body)))
      heading(x)
    }
    render-bib(s("bibliography"),size:12pt,leading:small-lead,entry-spacing:lead,hanging-indent:.5in)
  }
  if active{
    fresh()
    align(center,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if stem{v(2in)}
      [COPYRIGHT BY]
      if has(person){v(24pt);person}
      if has(year){v(24pt);year}
      v(44pt)
      text(size:14pt,style:"italic",weight:"bold",[Published by the Graduate School])
      v(30pt)
      [THE UNIVERSITY OF SOUTHERN MISSISSIPPI]
    })
    if has(m("ai_statement")){
      v(1fr)
      m("ai_statement")
    }
    fresh()
    set page(numbering:"i",margin:(top:1in,left:1in,right:1in,bottom:90pt),footer:folio("i"),footer-descent:3.5pt)
    counter(page).update(2)
    fresh()
    if has(s("abstract")){major([ABSTRACT]);s("abstract");fresh()}
    if named and has(s("acknowledgements")){major([ACKNOWLEDGMENTS]);s("acknowledgements");fresh()}
    if named and has(s("dedication")){major([DEDICATION]);s("dedication");fresh()}
    let outline-style(x,list:false)={
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show outline.entry:it=>{
        let is-h=it.element.func()==heading
        let k=if is-h{it.element.supplement}else{none}
        let pref=if k==[Chapter]{[CHAPTER #it.prefix() –]}
        else if k==[Appendix]{[APPENDIX #it.prefix() –]}
        else{it.prefix()}
        let body=if k==[Chapter]{upper(it.body())}else{it.body()}
        block(above:if list{20.6pt}else if it.level==1{20.6pt}else{15.6pt},below:0pt,
          link(it.element.location(),it.indented(pref,[#body #box(width:1fr,repeat([.],gap:.12em)) #it.page()])))
      }
      x
    }
    if body.any(x=>lev(x)>0) or intro.len()>0 or ("abstract","acknowledgements","dedication","bibliography","appendix","endnotes","schemes","musical-examples","abbreviations").any(k=>has(s(k))){
      major([TABLE OF CONTENTS],listed:false)
      outline-style(outline(title:none,target:heading.where(outlined:true),indent:12pt))
      fresh()
    }
    context{
      if not creative and query(figure.where(kind:table,outlined:true)).len()>0{
        major([LIST OF TABLES])
        outline-style(outline(title:none,target:figure.where(kind:table,outlined:true)),list:true)
        fresh()
      }
      if query(figure.where(kind:image,outlined:true)).len()>0{
        major([LIST OF ILLUSTRATIONS])
        outline-style(outline(title:none,target:figure.where(kind:image,outlined:true)),list:true)
        fresh()
      }
    }
    for (k,x) in (("schemes",[LIST OF SCHEMES]),("musical-examples",[LIST OF MUSICAL EXAMPLES]),("abbreviations",[LIST OF ABBREVIATIONS])){
      if has(s(k)){major(x);s(k);fresh()}
    }
    show figure:set block(above:lead,below:lead)
    set figure(numbering:n=>fig-num(n),gap:8pt)
    set math.equation(numbering:n=>[(#fig-num(n))])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let tag=if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering)]}
      if c.kind==table{
        tag
        linebreak()
        emph(c.body)
      }else{[#tag. #emph(c.body)]}
    }))
    set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:small-lead,spacing:small-lead)
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:small-lead,spacing:small-lead)
    let reset()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    if creative{
      if intro.len()>0{
        if not native-intro{major([INTRODUCTION])}
        {
          set heading(numbering:none,outlined:true,supplement:[Front matter])
          show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:12pt,weight:"regular",upper(h.body))))
          intro.join()
        }
        fresh()
      }
      if has(s("bibliography")){render-refs([WORKS CITED],kind:[Front matter]);fresh()}
    }else if intro.len()>0{
      // Preserve an explicitly supplied introduction with the main text.
      body=intro+body
    }
    if body.len()>0 or has(s("appendix")) or has(s("endnotes")) or (not creative and has(s("bibliography"))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:none,outlined:true,supplement:[Section])
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
        set text(size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        if creative{h.body}
        else{[CHAPTER #numbering("I",counter(heading).at(h.location()).first()) – #upper(h.body)]}
      }))
      let subsel=if stem{
        selector(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5))
      }else{selector(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:5))}
      show subsel:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show subsel:set text(size:12pt,weight:if stem{"bold"}else{"regular"})
      show subsel:set block(above:27.6pt,below:lead,sticky:true)
      show heading.where(level:2):set align(if stem{left}else{center})
      show heading.where(level:3):set text(style:if stem{"normal"}else{"italic"})
      show heading.where(level:3):set align(left)
      show heading.where(level:5):set align(if stem{left}else{center})
      show heading.where(level:5):set text(style:if stem{"normal"}else{"italic"})
      counter(heading).update(0)
      let styled={
        for item in body{
          let d=lev(item)
          if d==1{
            fresh()
            if stem{reset()}
            set heading(numbering:if creative{none}else{"I"},supplement:if creative{[Section]}else{[Chapter]})
            item
          }else if d>1 and stem{
            set heading(numbering:"1.1",supplement:[Section])
            item
          }else{item}
        }
      }
      if stem{styled}else{
        show heading.where(level:4):h=>emph[#h.body. ]
        oni-run-in-headings(styled,levels:(4,))
      }
      if has(s("appendix")){
        fresh()
        app-mode.update(true)
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let divider(h)=block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:12pt,weight:"regular",[
          APPENDIX #numbering("A",counter(heading).at(h.location()).first()) – #h.body
        ])))
        if not app.any(x=>lev(x)==1){
          {
            set heading(numbering:"A",supplement:[Appendix])
            show heading.where(level:1):divider
            heading([Supplementary material])
          }
          reset()
        }
        let app-styled={
          for item in app{
            let d=lev(item)
            if d==1{
              fresh()
              reset()
              set heading(numbering:"A",supplement:[Appendix])
              show heading.where(level:1):divider
              item
            }else if d>1 and stem{
              set heading(numbering:"A.1",supplement:[Appendix section])
              item
            }else if d>1{
              set heading(numbering:none,supplement:[Appendix section])
              item
            }else{item}
          }
        }
        if stem{app-styled}else{
          show heading.where(level:4):h=>emph[#h.body. ]
          oni-run-in-headings(app-styled,levels:(4,))
        }
      }
      if has(s("endnotes")){
        fresh()
        {
          set heading(numbering:none,supplement:[End matter])
          show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:12pt,weight:"regular",h.body)))
          heading([NOTES])
        }
        s("endnotes")
      }
      if not creative and has(s("bibliography")){
        fresh()
        render-refs(upper(m("references_title",d:"References")))
      }
    }
  }
}
