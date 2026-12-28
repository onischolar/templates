#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let phd=get("degree",d:"thesis")=="dissertation"
  let kind=if phd{[DISSERTATION]}else{[THESIS]}
  let named=not meta.is_blind
  let name=if named and meta.authors.len() > 0{meta.authors.first().name}else{""}
  let size=if get("font_size",d:"12")=="10"{10pt}else if get("font_size",d:"12")=="11"{11pt}else{12pt}
  let font=if get("font_style",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let lead=size*1.3
  let single=size*.15
  let style=get("heading_style",d:"apa")
  let apa=style=="apa"
  let runlevels=if apa{(5,6)}else if style in ("ama","asa"){(4,)}else{()}
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or has(at("abbreviations"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let grad=get("graduation")
  let pyramid(title)=context{
    let words=str(title).split(" ")
    let split(remaining,limit,depth)={
      if remaining.len()==0{return ()}
      if depth > 8{return none}
      for n in range(1,remaining.len()+1).rev(){
        let line=upper(remaining.slice(0,n).join(" "))
        let w=measure(line).width
        if w <= limit{
          if n==remaining.len(){return (line,)}
          let tail=split(remaining.slice(n),w - .5pt,depth+1)
          if tail!=none{return (line,)+tail}
        }
      }
      none
    }
    let result=if words.len() <= 36{split(words,6.5in,0)}else{none}
    set par(leading:single,spacing:single)
    if result==none{upper(title)}else{
      for (i,line) in result.enumerate(){
        if i>0{linebreak()}
        line
      }
    }
  }
  set document(title:if has(meta.title){meta.title}else{kind},author:if has(name){(name,)}else{()})
  set text(font:font,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  {
    set align(center)
    pyramid(meta.title)
    v(1fr)
    [A #kind]
    linebreak()
    [SUBMITTED IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]
    linebreak()
    [FOR THE DEGREE OF #if has(get("degree_name")){upper(get("degree_name"))}]
    linebreak()
    [IN THE GRADUATE SCHOOL OF THE]
    linebreak()
    [TEXAS WOMAN’S UNIVERSITY]
    v(1fr)
    if has(get("department")){[DEPARTMENT OF #upper(get("department"))]}
    if has(get("college")){linebreak();[COLLEGE OF #upper(get("college"))]}
    v(1fr)
    if has(name){
      [BY]
      linebreak()
      upper(name)
      if has(get("prior_degrees")){[, #upper(get("prior_degrees"))]}
    }
    v(1fr)
    [DENTON, TEXAS]
    if has(grad){linebreak();upper(grad)}
    if named and has(get("copyright_year")){
      v(1fr)
      [Copyright © #get("copyright_year") by #name]
    }
  }
  if full{
    set page(margin:(left:1in,right:1in,top:1in,bottom:1in+18pt),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:6pt)
    counter(page).update(2)
    set heading(numbering:none,outlined:true)
    show heading:set text(weight:"regular",size:size)
    show heading:set align(center)
    show heading:set block(above:0pt,below:lead,sticky:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
    let front(n,c,outlined:true)={
      pagebreak(weak:true)
      heading(outlined:outlined,n)
      c
    }
    if named and has(at("dedication")){front([DEDICATION],at("dedication"))}
    if named and has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    if has(at("abstract")){
      front([ABSTRACT],{
        {
          set align(center)
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          if has(name){upper(name);parbreak()}
          pyramid(meta.title)
          if has(grad){parbreak();upper(grad)}
        }
        at("abstract")
      })
    }
    context{
      if query(heading.where(outlined:true)).len() > 0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          set text(weight:"regular",style:"normal")
          show outline.entry:e=>context{
            let app=e.element.supplement==[Appendix]
            let apps=query(heading.where(level:1,supplement:[Appendix]))
            let first-app=app and apps.len()>0 and apps.first().location()==e.element.location()
            let pref=if e.element.numbering==none{none}else{e.prefix()}
            let title=if e.level==1 and not app{upper(e.body())}else{e.body()}
            let indent=if e.level <= 2{0pt}else{(e.level - 2)*.5in}
            link(e.element.location(),{
              if first-app{block(above:lead,below:lead,[APPENDICES])}
              block(above:lead,below:lead,inset:(left:indent),[#if pref!=none{[#pref ]}#title #box(width:1fr,repeat([.],gap:.04em)) #e.page()])
            })
          }
          outline(title:none,depth:if get("toc_depth",d:"3")=="6"{6}else{3},indent:0pt)
        },outlined:false)
      }
      if query(figure.where(kind:table)).len()>0{
        front([LIST OF TABLES],{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          show outline.entry:e=>block(above:lead,below:lead,link(e.element.location(),[#context numbering(e.element.numbering,..e.element.counter.at(e.element.location())). #e.body() #box(width:1fr,repeat([.],gap:.04em)) #e.page()]))
          outline(title:none,target:figure.where(kind:table))
        })
      }
      if query(figure.where(kind:image)).len()>0{
        front([LIST OF FIGURES],{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          show outline.entry:e=>block(above:lead,below:lead,link(e.element.location(),[#context numbering(e.element.numbering,..e.element.counter.at(e.element.location())). #e.body() #box(width:1fr,repeat([.],gap:.04em)) #e.page()]))
          outline(title:none,target:figure.where(kind:image))
        })
      }
      if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    }
    pagebreak(weak:true)
  }
  set page(margin:(left:1in,right:1in,top:1in,bottom:1in+18pt),numbering:if full{"1"}else{none},footer:if full{context align(center,counter(page).display("1"))}else{none},footer-descent:6pt)
  if full{counter(page).update(1)}
  show:oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p==0{none}else{pad(bottom:4pt,block(width:100%,align(left,[Table #context counter(figure.where(kind:table)).display("1") (continued)])))})
  set text(font:font,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:"I.",supplement:[Chapter],outlined:true)
  show heading:set text(weight:"regular",size:size)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    block(width:100%,sticky:true,above:0pt,below:lead,align(center,{
      if h.numbering!=none{
        [CHAPTER #context counter(heading).display("I")]
        parbreak()
      }
      upper(h.body)
    }))
  }
  show heading.where(level:2):set heading(numbering:none,supplement:[Section])
  show heading.where(level:3):set heading(numbering:none,supplement:[Section])
  show heading.where(level:4):set heading(numbering:none,supplement:[Section])
  show heading.where(level:5):set heading(numbering:none,supplement:[Section])
  show heading.where(level:6):set heading(numbering:none,supplement:[Section])
  let title-block(c,a)=block(width:100%,above:lead+size/2,below:lead,sticky:true,align(a,c))
  show heading.where(level:2):h=>title-block(if style=="ama"{strong(upper(h.body))}else if style=="asa"{upper(h.body)}else{strong(h.body)},if style in ("apa","chicago"){center}else{left})
  show heading.where(level:3):h=>title-block(if style=="asa"{emph(h.body)}else if style in ("apa","ama"){strong(h.body)}else{h.body},if style=="chicago"{center}else{left})
  show heading.where(level:4):h=>{
    if style=="ama"{strong[#h.body. ]}
    else if style=="asa"{emph[#h.body. ]}
    else{title-block(if apa{strong(emph(h.body))}else if style=="mla"{emph(h.body)}else{strong(h.body)},left)}
  }
  show heading.where(level:5):h=>{
    if apa{strong[#h.body. ]}
    else{title-block(emph(h.body),left)}
  }
  show heading.where(level:6):h=>{
    if apa{strong(emph[#h.body. ])}
    else{title-block(emph(h.body),left)}
  }
  show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(size:size)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table or apa,align(left,{
    if apa{
      strong[#c.supplement #context c.counter.display(c.numbering)]
      linebreak()
      emph(c.body)
    }else{
      [#c.supplement #context c.counter.display(c.numbering). #c.body]
    }
  }))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if apa{top}else{bottom})
  show table:set par(first-line-indent:0pt,leading:single,spacing:single)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
  show footnote.entry:set text(size:size)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  counter(heading).update(0)
  oni-run-in-headings(at("body"),levels:runlevels)
  if has(at("bibliography")){
    heading(numbering:none,if style=="mla"{[WORKS CITED]}else{[REFERENCES]})
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
  }
  if has(at("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.",supplement:[Appendix])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:0pt,below:lead,align(center,{
        [APPENDIX #context counter(heading).display("A")]
        parbreak()
        upper(h.body)
      }))
    }
    oni-run-in-headings(at("appendix"),levels:runlevels)
  }
}
