#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"thesis")=="dissertation"
  let kind=if phd{"Dissertation"}else{"Thesis"}
  let degree=if has(get("degree_name")){get("degree_name")}else{if phd{"Doctor of Philosophy"}else{"Master’s degree"}}
  let scientific=get("heading_numbering",d:"plain")=="numbered"
  let roman=get("chapter_numbering",d:"arabic")=="roman"
  let chapterwise=get("figure_numbering",d:"continuous")=="chapter"
  let ieee=get("figure_format",d:"apa")=="ieee"
  let full= (
    has(slot("abstract")) or has(slot("body")) or has(slot("bibliography")) or has(slot("appendix")) or has(slot("abbreviations"))
    or has(slot("bib_manual"))
    or (not meta.is_blind and (has(slot("dedication")) or has(slot("acknowledgements"))))
  )
  let normal-margin=(left:1.5in,right:1in,top:1in,bottom:1in)
  let single=1.8pt
  let double=15.6pt
  let numbered-margin=(..normal-margin,bottom:1in+12pt)
  let folio(fmt)=context place(top+center,dy:5.6pt,counter(page).display(fmt))
  set document(title:if has(meta.title){meta.title}else{kind},author:if has(author){(author,)}else{()})
  set page(paper:"us-letter",margin:(..normal-margin,top:1.75in),header:none,footer:none)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,justify:false,leading:double,spacing:double+10pt)
  let title=upper(meta.title)
  {
    set align(center)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    strong(title)
    v(1fr)
    if has(author){[by];v(10pt);author}
    v(1fr)
    [A #kind]
    v(22pt)
    [Submitted to the]
    if has(get("department")){linebreak();get("department")}
    if has(get("college")){linebreak();get("college")}
    linebreak()
    [In partial fulfillment of the requirement]
    linebreak()
    [For the degree of]
    linebreak()
    degree
    linebreak()
    [at]
    linebreak()
    [Rowan University]
    if has(get("defense_date")){linebreak();get("defense_date")}
    if visible and (has(get("chair")) or has(get("committee"))){
      v(1fr)
      if has(get("chair")){[#kind Chair: #get("chair")]}
      if has(get("committee")){
        v(12pt)
        [Committee Members:]
        linebreak()
        for c in str(get("committee")).split("\n").filter(c=>c!=""){c;linebreak()}
      }
    }else{v(1fr)}
  }
  if full{
    pagebreak(weak:true)
    set page(margin:normal-margin)
    if visible and has(slot("copyright")){
      align(center,slot("copyright"))
    }else if visible and has(get("copyright_year")) and has(author){
      align(center,[© #get("copyright_year") #author])
    }else{block(height:0pt)}
    // A copyright page or genuine blank is required, and always counted.
    pagebreak()
    set heading(numbering:none,outlined:false)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:25.6pt,sticky:true)
    set par(first-line-indent:(amount:.5in,all:true),leading:double,spacing:double+10pt)
    if visible and has(slot("dedication")){
      heading([Dedications])
      slot("dedication")
      pagebreak(weak:true)
    }
    set page(margin:numbered-margin,numbering:"i",footer:folio("i"),footer-descent:0pt)
    if visible and has(slot("acknowledgements")){
      heading([Acknowledgments])
      slot("acknowledgements")
      pagebreak(weak:true)
    }
    if has(slot("abstract")){
      heading(outlined:true,[Abstract])
      {
        set align(center)
        set par(first-line-indent:0pt,leading:single,spacing:single)
        if has(author){author;linebreak()}
        title
        if has(get("academic_year")){linebreak();get("academic_year")}
        if visible and has(get("chair_short")){linebreak();get("chair_short")}
        else if visible and has(get("chair")){linebreak();get("chair")}
        linebreak()
        degree
      }
      v(29.6pt)
      slot("abstract")
      pagebreak(weak:true)
    }
    let front-list(c,key,target,fig:false,column-label:[])={
      let marker=label("rowan-list-"+key)
      let extra=if fig{48pt}else{24pt}
      {
        set page(margin:(..numbered-margin,top:1in+extra),header-ascent:12pt,header:context{
          let s=query(marker).at(0,default:none)
          if s!=none and here().page()>s.location().page(){
            set par(first-line-indent:0pt,leading:single,spacing:single)
            align(center,strong([#c (Continued)]))
            if fig{v(10pt);grid(columns:(1fr,auto),column-label,[Page])}
          }
        })
        [#metadata(none)#marker]
        {
          show heading:set block(above:0pt,below:0pt)
          place(top+center,dy:-extra,heading(numbering:none,outlined:fig,c))
        }
        if fig{
          place(top+left,dy:-24pt,block(width:100%,grid(columns:(1fr,auto),column-label,[Page])))
        }
        set par(first-line-indent:0pt,leading:single,spacing:single)
        show outline.entry: e=>{
          let pref=if e.element.numbering==none{none}
            else if fig{[#e.prefix(). ]}
            else if e.level==1{[#e.prefix(): ]}
            else{e.prefix()}
          block(above:15.6pt,below:15.6pt,link(e.element.location(),e.indented(pref,[#e.body() #box(width:1fr,repeat([.],gap:.08em)) #e.page()])))
        }
        outline(title:none,target:target,depth:if fig{none}else{3},indent:18pt)
        pagebreak(weak:true)
      }
    }
    context{
      if query(heading.where(outlined:true)).len()>0{
        front-list([Table of Contents],"toc",heading.where(outlined:true))
      }
    }
    let body-figures=if has(slot("appendix")) or has(slot("abbreviations")){figure.where(kind:image).before(<rowan-appendix-start>)}else{figure.where(kind:image)}
    let body-tables=if has(slot("appendix")) or has(slot("abbreviations")){figure.where(kind:table).before(<rowan-appendix-start>)}else{figure.where(kind:table)}
    context if query(body-figures).len()>0{front-list([List of Figures],"figs",body-figures,fig:true,column-label:[Figure])}
    context if query(body-tables).len()>0{front-list([List of Tables],"tables",body-tables,fig:true,column-label:[Table])}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(margin:if full{numbered-margin}else{normal-margin},numbering:if full{"1"}else{none},header:none,footer:if full{folio("1")}else{none},footer-descent:0pt)
  show:oni-academic-defaults
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:double,spacing:double+10pt,justify:false)
  set heading(outlined:true,supplement:[Chapter],numbering:n=>[Chapter #numbering(if roman{"I"}else{"1"},n)])
  show heading.where(level:1): h=>{
    pagebreak(weak:true)
    if chapterwise{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
    }
    block(width:100%,sticky:true,above:0pt,below:25.6pt,align(center,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      set text(weight:"bold")
      if h.numbering!=none{
        context counter(heading).display(h.numbering)
        v(23.8pt)
      }
      h.body
    }))
  }
  show heading.where(level:2):set heading(numbering:if scientific{"1.1"}else{none},supplement:[Section])
  show heading.where(level:3):set heading(numbering:if scientific{"1.1.1"}else{none},supplement:[Section])
  show heading.where(level:4):set heading(numbering:if scientific{"1.1.1.1"}else{none},supplement:[Section])
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:if scientific{"1.1.1.1.1"}else{none},supplement:[Section])
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:2):set block(above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:single,spacing:single)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:single,spacing:single)
  show heading.where(level:4): hd=>strong([#if hd.numbering!=none{context counter(heading).display(hd.numbering);h(.4em)}#hd.body. ])
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): hd=>strong(emph([#if hd.numbering!=none{context counter(heading).display(hd.numbering);h(.4em)}#hd.body. ]))
  set figure(numbering:if chapterwise{n=>[#counter(heading).get().first().#n]}else{"1"},gap:8pt)
  show figure:set block(above:43.2pt,below:43.2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if ieee{bottom}else{top})
  show figure.caption: c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    set text(size:12pt,weight:"regular",style:"normal")
    if c.kind==image and ieee{
      emph([#c.supplement #c.counter.display(c.numbering).])
      [ #c.body]
    }else{
      strong([#c.supplement #c.counter.display(c.numbering)])
      v(10pt)
      emph(c.body)
    }
  }))
  show:oni-figures.with(layout:p=>{
    set block(above:0pt,below:0pt)
    if p.above{p.words;block(width:100%,above:0pt,below:0pt,sticky:true,p.captions);v(8pt);p.body}
    else{p.body;v(8pt);p.captions}
    if p.note!=none{
      block(width:100%,above:4pt,align(left,{
        set par(first-line-indent:0pt,leading:double,spacing:double)
        [#emph([Note.]) #p.note]
      }))
    }
    p.footnotes
  })
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:left+top)
  show table:set text(size:12pt)
  show table:set par(leading:single,spacing:single,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  counter(heading).update(0)
  oni-run-in-headings(slot("body"),levels:(4,5,6,7,8,9))
  if has(slot("bibliography")){
    heading(numbering:none,supplement:auto,[References])
    set par(leading:single,spacing:13.8pt,first-line-indent:0pt)
    if slots.bib_entries.len()>0{
      if has(slot("bib_manual")){slot("bib_manual");v(13.8pt)}
      for e in slots.bib_entries{
        let item=oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:.5in,leading:single,entry-spacing:13.8pt)
        context block(above:0pt,below:13.8pt,breakable:oni-exceeds-page(item),item)
      }
    }else{render-bib(slot("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:13.8pt)}
  }
  if has(slot("appendix")) or has(slot("abbreviations")){
    pagebreak(weak:true)
    [#metadata(none) <rowan-appendix-start>]
    context{
      let n=query(heading.where(level:1,supplement:[Appendix])).len()
      counter(heading).update(0)
      set heading(numbering:nr=>if n>1{[Appendix #numbering("A",nr)]}else{[Appendix]},supplement:[Appendix])
      // Appendix figures and tables are excluded by front-list selectors.
      show heading.where(level:1):set heading(supplement:[Appendix])
      set figure(numbering:n=>[#counter(heading).display("A")#n])
      // Reset figures/tables for each appendix even when main text uses continuous numbering.
      show heading.where(level:1): h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        h
      }
      if has(slot("appendix")){
        oni-run-in-headings(slot("appendix"),levels:(4,5,6,7,8,9))
      }
      if has(slot("abbreviations")){
        heading([Nomenclature and Symbols])
        slot("abbreviations")
      }
    }
  }
}
