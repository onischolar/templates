#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let blind=meta.is_blind
  let accepted=not blind and meta.at("iclr_accepted",default:false)
  let aa=if blind {()} else {meta.authors}
  let title=meta.title
  let serif=latin-serif
  let width=5.5in
  let author-mark(_)="*"
  let bar(n)="0"*calc.max(0,3 - str(n).len())+str(n)
  let ink=rgb("#b3b3b3")
  let caps(body)={show regex("[a-z]+"): t=>text(size:.83em,upper(t.text));body}
  set document(title:title,author:aa.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.5in,top:80pt,bottom:64pt),header-ascent:41.6pt,footer-descent:21pt,
    header:{
      if blind or accepted {
        set text(font:serif,size:10pt,top-edge:.8em,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
        align(left,if blind {[Under review as a conference paper at ICLR 2027]} else {[Published as a conference paper at ICLR 2027]})
        v(3pt);line(length:100%,stroke:.4pt)
      }
    },
    footer:context align(center,text(font:serif,size:10pt,counter(page).display("1"))),
    foreground:if blind {context {
      let i=counter(page).get().first() - 1
      set text(font:latin-sans,size:8pt,weight:"bold",fill:ink,top-edge:.8em,bottom-edge:0pt)
      for j in range(54) {
        place(top+left,dx:71pt,dy:80.8pt+j*12pt,box(width:15.5pt,align(right,bar(i*54+j))))
      }
    }} else {none})
  set text(font:serif,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:3pt,spacing:6pt,justify:true)
  show regex("\\S{37,}"): t=>t.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show link: set text(fill:rgb("#00188a"))
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"regular")
  show heading: it=>context {
    let prefix=if it.numbering==none {[]} else {[#numbering(it.numbering,..counter(heading).at(it.location()))#h(if it.depth==1 {1.1em} else {.9em})]}
    block([#prefix#caps(it.body)])
  }
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:12pt,below:16pt,sticky:true)
  show heading.where(level:2): set text(size:10pt)
  show heading.where(level:2): set block(above:10pt,below:5pt)
  show heading.where(level:3): set text(size:10pt)
  show heading.where(level:3): set block(above:8pt,below:4pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,weight:"bold")
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
  set table(inset:(x:4pt,y:2.8pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))
  show table: set par(first-line-indent:0pt,leading:3pt)
  show table: set text(size:10pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body}else{[#it.supplement #it.counter.display(it.numbering): #it.body]}
    layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap))
  }
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set footnote.entry(separator:line(length:144pt,stroke:.42pt),clearance:9pt,gap:5pt)
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): oni-raw-block
  let person(i,a)=block(width:100%,sticky:true,inset:(left:6pt),{
    set par(first-line-indent:0pt,leading:3.5pt,spacing:1pt,justify:false)
    block(sticky:true,[#strong(a.name)#if a.at("equal_contribution",default:false) {super("*")}#if i==0 and "author-note" in slots {footnote(numbering:author-mark,slots.at("author-note"))}])
    for p in a.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n not in ("",none){n}else{u.at("name",default:"")}}).filter(v=>v not in ("",none)).dedup() {block(p)}
    let e=a.at("email",default:"")
    if e!="" {block(text(font:mono-stack,size:9pt,link("mailto:"+e,e)))}
  })
  block({
    set par(first-line-indent:0pt,leading:6pt,spacing:3pt,justify:false)
    block(sticky:true,text(size:17.3pt,caps(title)))
    v(21pt)
    if blind {
      block(sticky:true,inset:(left:6pt))[*Anonymous authors*]
      block(inset:(left:6pt))[Paper under double-blind review]
    } else if aa.len()>0 {
      let cols=if aa.len()==1 {1} else {2}
      grid(columns:(1fr,)*cols,column-gutter:14pt,row-gutter:11pt,..aa.enumerate().map(((i,a))=>person(i,a)))
    }
  })
  if not blind and "author-note" in slots {counter(footnote).update(0)}
  if "abstract" in slots {
    v(if blind {25pt} else {20pt})
    align(center,block(sticky:true,text(size:12pt,caps([Abstract]))))
    v(10pt)
    block(inset:(x:36pt),{
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      slots.abstract
    })
    v(11.5pt)
  }
  slots.body
  let back-heading(title,ack:false)={
    show heading.where(level:1):set text(size:10pt)
    show heading.where(level:1):set block(above:if ack {8pt}else{10pt},below:if ack {4pt}else{5pt})
    heading(level:1,numbering:none,title)
  }
  let disclosure=slots.at("ai-declaration",default:none)
  if disclosure!=none {back-heading([AI use statement]);disclosure}
  if "ethics-statement" in slots {back-heading([Ethics statement]);slots.at("ethics-statement")}
  if "reproducibility-statement" in slots {back-heading([Reproducibility statement]);slots.at("reproducibility-statement")}
  if not blind and "acknowledgements" in slots {back-heading([Acknowledgments],ack:true);slots.acknowledgements}
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:6pt,hanging-indent:10pt)
  }
  if "appendix" in slots {
    if meta.at("iclr_appendix_new_page",default:false) {pagebreak(weak:true)}
    counter(heading).update(0);set heading(numbering:"A.1")
    slots.appendix
  }
  if "supplementary-material" in slots {
    heading(numbering:none)[Supplementary material]
    slots.at("supplementary-material")
  }
}
