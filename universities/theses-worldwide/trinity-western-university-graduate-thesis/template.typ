#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let name=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let kind=get("degree_type",d:"Thesis")
  let degree=get("degree")
  let faculty=get("faculty",d:"Faculty of Graduate Studies")
  let fs=if get("font_size")=="11"{11pt}else{12pt}
  let lead=fs*.5
  let face=if get("font_choice")=="Arial"{("Arial",)+latin-sans}else if get("font_choice")=="Calibri"{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let sheet=(paper:"us-letter",margin:(left:1.25in,right:1in,top:1.25in,bottom:1in))
  let active=("abstract","acknowledgements","dedication","abbreviations","body","endnotes","bibliography","bib_manual","appendix","index").any(k=>has(at(k)))
  let next()=pagebreak(weak:true)
  let shorten(x)={
    let words=x.split(" ").filter(w=>w!="")
    let out=""
    for word in words{
      let v=if out==""{word}else{out+" "+word}
      if v.len()<=50{out=v}else{break}
    }
    if out==""{kind}else{out}
  }
  let run-title=shorten(if has(get("running_title")){get("running_title")}else{meta.title})
  let hdr(n)=context{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    grid(columns:(1fr,auto),column-gutter:8pt,align:left+top,upper(run-title),counter(page).display(n))
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(..sheet,numbering:none)
  set text(font:face,size:fs,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0.5in,justify:false)
  let centre(x)=if has(x){block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt);align(center,x)})}
  centre(upper(meta.title))
  v(20pt)
  if has(name){centre([by]);v(20pt);centre(upper(name))}
  if named and has(get("prior_degrees")){v(8pt);centre(get("prior_degrees"))}
  v(1fr)
  centre(kind)
  centre([Submitted in Partial Fulfillment of the Requirements for \ the Degree of])
  if has(degree){v(18pt);centre(upper(degree))}
  if has(get("program")){centre(get("program"))}
  v(18pt)
  centre([in the])
  v(16pt)
  centre(upper(faculty))
  v(10pt)
  centre([TRINITY WESTERN UNIVERSITY])
  v(1fr)
  if has(get("date")){centre(get("date"))}
  if has(name) or has(get("copyright_year")){v(12pt);centre([© #name #get("copyright_year")])}
  if active{
    next()
    set page(..sheet,numbering:"i",header:hdr("i"),header-ascent:10pt,footer:none)
    counter(page).update(2)
    show heading:set text(size:fs,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:0pt)
    show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
    let part(t,b,listed:true)=if has(b){
      next()
      {
        show heading:h=>block(width:100%,above:0pt,below:16pt,sticky:true,align(center,h.body))
        heading(level:1,numbering:none,outlined:listed,t)
      }
      b
    }
    if named and (has(name) or has(get("committee"))){
      part([DECLARATION OF COMMITTEE],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        [The following individuals certify that they have read, and recommend to the #faculty for acceptance, the #lower(kind) entitled:]
        parbreak()
        meta.title
        parbreak()
        [submitted by #name in partial fulfillment of the requirements for the degree of #degree in #faculty.]
        v(18pt)
        align(center,[Degree Committee Members])
        v(10pt)
        for row in get("committee").split("\n").filter(x=>x!=""){
          let parts=row.split("|")
          parts.first()
          if parts.len()>1{linebreak();parts.at(1)}
          parbreak()
        }
      })
    }
    if named{part([ACKNOWLEDGEMENTS],at("acknowledgements"));part([DEDICATION],at("dedication"))}
    if has(at("abstract")){
      part([ABSTRACT],{
        at("abstract")
        if meta.keywords_list.len()>0{v(10pt);[Keywords: #meta.keywords_list.join(", ")]}
      })
    }
    let anchor=<oni-local-body-start>
    let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
    {
      show outline.entry:e=>link(e.element.location(),e.indented(e.prefix(),[
        #e.body() #h(.25em)#box(width:1fr,e.fill)#h(.25em)#context {
          let start=query(anchor).first(default:none)
          numbering(if start!=none and e.element.location().page()>=start.location().page(){"1"}else{"i"},..counter(page).at(e.element.location()))
        }
      ]))
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
      if nodes(at("body")).any(x=>x.func()==heading){part([TABLE OF CONTENTS],outline(title:none,depth:4))}
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        context if query(figure.where(kind:k)).any(x=>x.outlined){part(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    part([LIST OF ABBREVIATIONS],at("abbreviations"))
    next()
    set page(..sheet,numbering:"1",header:hdr("1"),header-ascent:10pt,footer:none)
    counter(page).update(1)
    [#metadata(none)<oni-local-body-start>]
    counter(heading).update(0)
    let num(..ns)={
      let n=ns.pos()
      if n.len()==1{[Chapter #n.first()]}else{numbering("1.1",..n)}
    }
    set heading(numbering:num,supplement:[Section])
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:1):h=>{next();block(width:100%,above:0pt,below:lead+10pt,sticky:true,align(center,h))}
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(style:"italic",weight:"regular")
    show heading.where(level:5):set text(style:"italic",weight:"regular")
    show quote.where(block:true):set par(first-line-indent:0pt,leading:0pt,spacing:lead)
    show footnote.entry:set text(size:fs)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set figure(numbering:"1",gap:6pt)
    show figure.caption:set text(size:fs)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    at("body")
    if has(at("endnotes")){next();heading(level:1,numbering:none)[END NOTES];at("endnotes")}
    if has(at("bibliography")) or has(at("bib_manual")){
      next()
      heading(level:1,numbering:none)[REFERENCES]
      if has(at("bibliography")){render-bib(at("bibliography"),size:fs,hanging-indent:0.5in,leading:lead,entry-spacing:lead)}
      else{at("bib_manual")}
    }
    if has(at("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):h=>context{
        next()
        block(width:100%,above:0pt,below:lead+10pt,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).get().first()): #h.body])))
      }
      if not nodes(at("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
      at("appendix")
    }
    if has(at("index")){next();heading(level:1,numbering:none)[INDEX];at("index")}
  }
}
