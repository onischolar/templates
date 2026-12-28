#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let phd=get("degree",d:"thesis")=="dissertation"
  let kind=if phd{"Dissertation"}else{"Thesis"}
  let visible=not meta.is_blind
  let name=if visible and meta.authors.len() > 0{meta.authors.first().name}else{""}
  let degree=get("degree_name")
  let grad=get("graduation")
  let major=get("major")
  let single=1.8pt
  let double=15.6pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")) or has(at("vita"))
    or has(at("abbreviations"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let rows=if has(get("committee_members")){str(get("committee_members")).split("\n").filter(s=>s!="")}else{()}
  let blank-marker=<utrgv-blank>
  let folio(n)=context{
    if not query(blank-marker).any(m=>m.location().page()==here().page()){
      align(center,counter(page).display(n))
    }
  }
  // The title and committee use identical descending line widths, without changing the words.
  let pyramid(title)=context{
    let words=str(title).split(" ")
    let partition(remaining,limit,depth)={
      if remaining.len()==0{return ()}
      if depth > 8{return none}
      for n in range(1,remaining.len()+1).rev(){
        let line=upper(remaining.slice(0,n).join(" "))
        let w=measure(line).width
        if w <= limit{
          if n==remaining.len(){return (line,)}
          let tail=partition(remaining.slice(n),w - .5pt,depth+1)
          if tail!=none{return (line,)+tail}
        }
      }
      none
    }
    let result=if words.len() <= 36{partition(words,6.5in,0)}else{none}
    if result==none{upper(title)}
    else{for (i,line) in result.enumerate(){if i>0{linebreak()};line}}
  }
  let blank()={
    pagebreak(weak:true)
    [#metadata(none)#blank-marker#box(width:0pt,height:0pt)]
    pagebreak(weak:false)
  }
  // Intentionally blank front-matter versos are omitted from logical pagination.
  let finish-front(start,end,mode:"odd")=context{
    let ends=query(end)
    let last=if ends.len() > 0{ends.first().location().page()}else{here().page()}
    let found=query(start)
    let began=if found.len() > 0{found.first().location().page()}else{last}
    let pages=last - began + 1
    pagebreak(weak:true)
    if mode=="always" or (mode=="one" and pages==1) or (mode=="odd" and calc.odd(pages)){
      [#metadata(none)#blank-marker#box(width:0pt,height:0pt)]
      pagebreak(weak:false)
      counter(page).update(n=>n - 1)
    }
  }
  set document(title:if has(meta.title){meta.title}else{kind},author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:0pt,justify:false)
  {
    set align(center)
    v(1in)
    pyramid(meta.title)
    v(1fr)
    [A #kind]
    if has(name){linebreak();[by];linebreak();upper(name)}
    v(1fr)
    [Submitted in Partial Fulfillment of the #linebreak() Requirements for the Degree of]
    if has(degree){linebreak();upper(degree)}
    if has(major){v(43.2pt);[Major Subject: #major]}
    v(1.4fr)
    {
      set par(leading:single,spacing:single)
      [The University of Texas Rio Grande Valley]
      if has(grad){linebreak();grad}
    }
    v(12pt)
  }
  if full{
    blank()
    {
      set align(center)
      v(1in)
      pyramid(meta.title)
      v(double)
      {
        set par(leading:single,spacing:single)
        [A #kind]
        if has(name){linebreak();[by];linebreak();upper(name)}
      }
      v(1fr)
      [COMMITTEE MEMBERS]
      if visible and has(get("chair")){
        v(.6fr)
        block(breakable:false,{
          set par(leading:single,spacing:single)
          get("chair")
          linebreak()
          [Chair of Committee]
        })
      }
      if visible and has(get("cochair")){
        v(.6fr)
        block(breakable:false,{
          set par(leading:single,spacing:single)
          get("cochair")
          linebreak()
          [Co-Chair of Committee]
        })
      }
      if visible{
        for member in rows{
          v(.6fr)
          block(breakable:false,{
            set par(leading:single,spacing:single)
            member
            linebreak()
            [Committee Member]
          })
        }
      }
      v(1fr)
      grad
    }
    blank()
    align(center+horizon,{
      if visible{
        let year=get("copyright_year")
        [Copyright #if has(year){year}else{if has(grad){str(grad).split(" ").last()}} #name]
        linebreak()
        [All Rights Reserved]
      }else{[All Rights Reserved]}
    })
    blank()
    counter(page).update(3)
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    set heading(numbering:none,outlined:true)
    show heading:set align(center)
    show heading:set text(weight:"regular",size:12pt)
    show heading:set block(above:0pt,below:double,sticky:true)
    set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true),justify:false)
    let front(n,c,key,mode:"odd",outlined:true)={
      let start=label("utrgv-front-"+key)
      let end=label("utrgv-end-"+key)
      v(1in)
      [#heading(outlined:outlined,n)#start]
      c
      [#metadata(none)#end]
      finish-front(start,end,mode:mode)
    }
    if has(at("abstract")){
      front([ABSTRACT],{
        {
          set par(first-line-indent:0pt,leading:double,spacing:double)
          let first=if visible and has(get("abstract_name")){get("abstract_name")}else{name}
          context{
            let vitae=query(<utrgv-vita>)
            let count=if vitae.len() > 0{counter(page).at(vitae.first().location()).first()}else{counter(page).final().first()}
            let tables=query(figure.where(kind:table)).len()
            let figures=query(figure.where(kind:image)).len()
            let nr=if has(get("reference_count")){get("reference_count")}else{str(slots.bib_entries.len())}
            [#if has(first){[#first, ]}#underline(meta.title). #if has(degree){degree}#if has(get("degree_abbrev")){[ (#get("degree_abbrev"))]}#if has(grad){[, #grad]}#if count > 0{[, #count pp.]}#if tables > 0{[, #tables tables]}#if figures > 0{[, #figures figures]}#if has(nr){[, #nr references]}.]
          }
        }
        at("abstract")
      },"abstract",mode:"one")
    }
    if visible and has(at("dedication")){front([DEDICATION],at("dedication"),"dedication",mode:"always")}
    if visible and has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"),"ack",mode:"always")}
    context{
      if query(heading.where(outlined:true)).len() > 0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          align(right,[Page])
          v(4pt)
          show outline.entry:e=>{
            let pref=if e.element.numbering==none{none}else if e.level==1{[#e.prefix(): ]}else{e.prefix()}
            block(above:8.7pt,below:8.7pt,link(e.element.location(),e.indented(pref,[#if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.08em)) #e.page()])))
          }
          outline(title:none,depth:if get("toc_depth",d:"3")=="5"{5}else if get("toc_depth",d:"3")=="2"{2}else{3},indent:36pt)
        },"toc",outlined:false)
      }
      if query(figure.where(kind:table)).len() > 1{
        front([LIST OF TABLES],{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          align(right,[Page])
          show outline.entry:e=>block(above:double,below:double,link(e.element.location(),e.indented([#e.prefix(): ],[#e.body() #box(width:1fr,repeat([.],gap:.08em)) #e.page()])))
          outline(title:none,target:figure.where(kind:table))
        },"lot")
      }
      if query(figure.where(kind:image)).len() > 1{
        front([LIST OF FIGURES],{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          align(right,[Page])
          show outline.entry:e=>block(above:double,below:double,link(e.element.location(),e.indented([#e.prefix(): ],[#e.body() #box(width:1fr,repeat([.],gap:.08em)) #e.page()])))
          outline(title:none,target:figure.where(kind:image))
        },"lof")
      }
      if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"),"abbr")}
    }
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{folio("1")}else{none},footer-descent:24pt)
  show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{pad(bottom:4pt,block(width:100%,align(left,[Table #context counter(figure.where(kind:table)).display("1") (cont.)])))},table-align:left)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:true),justify:get("justification",d:"left")=="full")
  set heading(numbering:n=>[CHAPTER #numbering("I",n)],supplement:[Chapter],outlined:true)
  show heading:set text(weight:"regular",size:12pt)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(above:double+7pt,below:double,sticky:true)
  show heading.where(level:2):set block(above:double+7pt,below:double,sticky:true)
  show heading.where(level:3):set block(above:double+7pt,below:double,sticky:true)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    v(1in)
    block(width:100%,sticky:true,above:0pt,below:double,align(center,{
      if h.numbering!=none{
        context counter(heading).display(h.numbering)
        v(double)
      }
      upper(h.body)
    }))
  }
  show heading.where(level:2):set heading(numbering:none,supplement:[Section])
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set heading(numbering:none,supplement:[Section])
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:3):set align(left)
  show heading.where(level:4):set heading(numbering:none,supplement:[Section])
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none,supplement:[Section])
  show heading.where(level:4):h=>strong[#h.body. ]
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):h=>strong(emph[#h.body. ])
  show quote.where(block:true):set block(inset:(left:1in,right:1in))
  show quote.where(block:true):set par(leading:double,spacing:double,first-line-indent:0pt,justify:true)
  set figure(numbering:"1",gap:8pt)
  show figure:set block(above:double,below:double)
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table:set text(size:10pt)
  show table:set par(leading:single,spacing:single,first-line-indent:0pt)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
  counter(heading).update(0)
  oni-run-in-headings(at("body"),levels:(4,5,6,7,8,9))
  if has(at("bibliography")){
    heading(numbering:none,[REFERENCES])
    set par(leading:single,spacing:double,first-line-indent:0pt)
    render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:double)
  }
  if has(at("appendix")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):h=>align(center+horizon,h.body)
      context{
        let c=query(heading.where(level:1,supplement:[Appendix])).len()
        heading(numbering:none,if c > 1{[APPENDICES]}else{[APPENDIX]})
      }
    }
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix],outlined:false)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      align(center+horizon,[APPENDIX #context counter(heading).display("A")])
      pagebreak(weak:true)
      v(1in)
      block(width:100%,sticky:true,above:0pt,below:double,align(center,[
        APPENDIX #context counter(heading).display("A") #linebreak()
        #upper(h.body)
      ]))
    }
    oni-run-in-headings(at("appendix"),levels:(4,5,6,7,8,9))
  }
  if visible and has(at("vita")){
    pagebreak(weak:true)
    [#metadata(none)<utrgv-vita>]
    v(1in)
    {
      show heading.where(level:1): h=>block(width:100%,above:0pt,below:double,sticky:true,align(center,h.body))
      heading(numbering:none,outlined:true,[VITA])
    }
    at("vita")
  }
}
