#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in (none, "") { fallback } else { v }
  }
  let part(k)=slots.at(k, default: none)
  let has(k)=part(k) not in (none, [], [ ])
  let named=not meta.is_blind
  let authors=if named { meta.authors.map(a => a.name) } else { () }
  let doc=field("degree")=="doctoral"
  let degree=field("degree_title", fallback: if doc {"Doctor of Philosophy"} else {"Master of Science"})
  let font=if doc {latin-sans} else {latin-serif}
  let lead=if doc {3.6pt} else {2.4pt}
  let pitch=12pt+lead
  let left-margin=if doc {85pt} else {108pt}
  let right-margin=if doc {59pt} else {59pt}
  let top-margin=if doc {72pt} else {66pt}
  let bottom-margin=if doc {72pt} else {60pt}
  let next()=pagebreak(weak:true)
  let centre(c, size:12pt, weight:"regular", below:0pt)=block(width:100%,above:0pt,below:below,{
    set text(size:size,weight:weight)
    set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    align(center,c)
  })
  let front-heading(c, major:false, outlined:false)={
    show heading: it=>it.body
    let c=heading(level:1,numbering:none,outlined:outlined,c)
    if major and not doc { v(65pt) }
    if major and not doc {
      block(width:100%,below:35pt,sticky:true,text(size:24.8pt,weight:"bold",c))
    } else if major and doc {
      block(width:100%,below:pitch,sticky:true,text(size:16pt,weight:"bold",c))
    } else {
      centre(c,size:if doc {12pt} else {20.7pt},weight:if doc {"bold"} else {"regular"},below:if doc {pitch} else {48pt})
    }
  }
  set document(title:meta.title,author:authors)
  set text(font:font,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:if doc {18pt} else {27pt},all:false),leading:lead,spacing:if doc {6pt} else {lead})
  show link:set text(fill:black)
  set page(paper:"us-letter",footer-descent:if doc{24pt}else{3pt},margin:(left:left-margin,right:right-margin,top:top-margin,bottom:bottom-margin),numbering:none,header:none,
    footer:context if doc {align(center,move(dx:-13pt,text(size:10pt,counter(page).display("1"))))})
  {
    centre([Instituto Tecnológico y de Estudios Superiores de Monterrey],size:14.3pt,weight:if doc {"bold"}else{"regular"},below:27pt)
    centre([Campus #field("campus",fallback:"Monterrey")],below:28pt)
    centre([School of Engineering and Sciences],size:14.3pt,weight:if doc {"bold"}else{"regular"})
    v(if doc {35pt}else{40pt})
    block(width:100%,height:50pt,above:0pt,below:0pt,{
      if has("university-logo") {
        // The graphic is supplied by the author; no official file is bundled.
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        show image:set image(width:145pt,height:50pt,fit:"contain")
        centre(part("university-logo"))
      }
    })
    v(if doc {55pt}else{75pt})
    centre(meta.title,size:if doc {16pt}else{14.3pt},weight:"bold",below:14pt)
    centre(if doc {[A dissertation presented by]}else{[A thesis presented by]},below:14pt)
    if authors.len()>0 {centre(authors.join(", "),size:14.3pt,weight:"bold",below:14pt)}
    centre([Submitted to the \ School of Engineering and Sciences \ in partial fulfillment of the requirements for the degree of],below:14pt)
    centre(degree,below:14pt)
    if field("program")!="" {
      centre(if doc {[In]}else{[in]},below:14pt)
      centre(field("program"))
    }
    v(1fr)
    centre([#field("city")#if field("date")!="" {[, #field("date")]}])
    v(12pt)
  }
  next()
  set page(numbering:if doc {"1"}else{"i"},footer:context align(center,move(dx:if doc{-13pt}else{0pt},text(size:if doc{10pt}else{12pt},counter(page).display(if doc{"1"}else{"i"})))))
  // Public deposits can omit signed approval leaves. An author-supplied approval is kept as content, never fabricated.
  if named and has("approval") {
    part("approval")
    next()
  }
  if named and has("dedication") {
    front-heading([Dedication])
    part("dedication")
    next()
  }
  if named and has("acknowledgements") {
    front-heading([Acknowledgements])
    part("acknowledgements")
    next()
  }
  if has("abstract") {
    centre(meta.title,size:if doc {12pt}else{17.2pt},weight:"bold",below:lead)
    if authors.len()>0 {
      centre(if doc {[By]}else{[by]},size:if doc {12pt}else{17.2pt},below:lead)
      centre(authors.join(", "),size:if doc {12pt}else{17.2pt},below:if doc {pitch}else{18pt})
    }
    {
      show heading: it=>it.body
      let abstract-label=heading(level:1,numbering:none,outlined:true)[Abstract]
      if doc {
        block(width:100%,below:2pt,sticky:true,text(size:16pt,weight:"bold",abstract-label))
      } else {
        centre(abstract-label,size:17.2pt,below:35pt)
      }
    }
    part("abstract")
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    front-heading([List of Figures],major:true,outlined:true)
    set text(size:if doc {10pt}else{12pt})
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    front-heading([List of Tables],major:true,outlined:true)
    set text(size:if doc {10pt}else{12pt})
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    if doc {
      show heading: it=>it.body
      centre(heading(level:1,numbering:none,outlined:false)[Contents],size:14pt,weight:"bold",below:pitch)
    } else {front-heading([Contents],major:true)}
    set text(size:if doc {9pt}else{12pt})
    outline(title:none,depth:4,indent:auto)
    next()
  }
  let first-page()=query(heading.where(level:1)).any(it=>it.location().page()==here().page()) or query(<tec-body-start>).any(it=>it.location().page()==here().page())
  let current-chapter()=query(heading.where(level:1)).filter(it=>it.location().page()<=here().page()).last(default:none)
  let hnum(it)=context if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}
  set page(numbering:"1",header-ascent:15pt,
    header:context if not doc and not first-page() {
      let h=current-chapter()
      grid(columns:(1fr,auto),column-gutter:6pt,
        if h!=none {text(style:"italic",upper([#if h.numbering!=none {[#h.supplement #hnum(h). ]}#h.body]))},
        counter(page).display("1"))
    },
    footer:context if doc or first-page(){align(center,move(dx:if doc{-13pt}else{0pt},text(size:if doc{10pt}else{12pt},counter(page).display("1"))))})
  if not doc { counter(page).update(1) }
  [#metadata(none)<tec-body-start>]
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:[Chapter])
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):it=>{
    next()
    if it.numbering!=none {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      if not doc or it.supplement==[Appendix] {counter(math.equation).update(0)}
    }
    if doc {
      block(width:100%,above:0pt,below:lead,sticky:true,text(size:16pt,weight:"bold")[#if it.numbering!=none {[#hnum(it). ]}#it.body])
    } else {
      v(65pt)
      if it.numbering!=none {
        block(width:100%,above:0pt,below:23pt,sticky:true,text(size:24.8pt,weight:"bold")[#it.supplement #hnum(it)])
      }
      block(width:100%,above:0pt,below:36pt,sticky:true,text(size:24.8pt,weight:"bold",it.body))
    }
  }
  show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:if doc {13pt}else{17.2pt},weight:"bold")[#hnum(it) #it.body])
  show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:if doc {11pt}else{14.3pt},weight:"bold")[#hnum(it) #it.body])
  show heading.where(level:4):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:12pt,weight:"bold")[#hnum(it) #it.body])
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and el.numbering==none {link(it.target,el.body)}else{it}
  }
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:lead)
  show figure.where(kind:image):set figure(supplement:if doc {[Fig.]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:cap=>block(width:100%,above:0pt,below:0pt,sticky:true,{
    set text(size:if doc {9pt}else{12pt})
    set par(first-line-indent:0pt,justify:false,leading:2pt)
    align(if doc {left}else{center},cap)
  })
  set figure.caption(separator:if doc {[. ]}else{[: ]})
  show figure:set block(above:lead,below:lead)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:if doc {n=>[(#n)]}else{n=>[(#counter(heading).get().first().#n)]})
  show footnote.entry:set text(size:10pt)
  if has("introduction") {
    let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(level:1)[Introduction]};intro-content
  }
  if has("body") {part("body")}
  if has("conclusions") {
    heading(level:1)[Conclusions]
    part("conclusions")
  }
  if has("appendix") {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    let app=part("appendix")
    let heads=app.fields().at("children",default:(app,)).filter(x=>x.func()==heading and x.depth==1)
    if heads.len()==0{heading(level:1)[Appendix]}
    app
  }
  if has("bibliography") or has("bib_manual") {
    heading(level:1,numbering:none)[Bibliography]
    if has("bibliography") {
      render-bib(part("bibliography"),size:if doc {9pt}else{12pt},leading:lead,entry-spacing:lead,hanging-indent:18pt)
    } else {part("bib_manual")}
  }
  if named and has("biography") {
    heading(level:1,numbering:none)[Curriculum Vitae]
    part("biography")
  }
}
