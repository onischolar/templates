#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"Dissertation"}else{"Thesis"}
  let font-name=get("font_name",d:"times")
  let fonts=if font-name=="arial"{
    ("Arial",)+latin-sans
  }else if font-name=="calibri"{
    ("Calibri",)+latin-sans
  }else if font-name=="courier"{
    ("Courier",)+mono-stack
  }else if font-name=="garamond"{
    ("Garamond",)+latin-serif
  }else{
    ("Times New Roman",)+latin-serif
  }
  let reference-title=if get("bibliography_heading")=="bibliography"{[Bibliography]}else if get("bibliography_heading")=="works-cited"{[Works Cited]}else{[References]}
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("preface"))
    or has(at("symbols"))
    or has(at("abbreviations"))
    or has(at("endnotes"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements")) or has(at("vita"))))
  )
  let folio=context align(center,counter(page).display("1"))
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let committee=get("committee").split("\n").filter(x=>x!="")
  let sign-line(n,space:30pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(space)
    pdf.artifact(line(length:100%,stroke:.6pt))
    linebreak()
    n
  })
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:fonts,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  [#metadata(none)<gvsu-title>]
  {
    set align(center)
    meta.title
    if has(name){parbreak();name}
    v(96pt)
    [A #type-name Submitted to the Graduate Faculty of]
    linebreak()
    [GRAND VALLEY STATE UNIVERSITY]
    linebreak()
    [In]
    linebreak()
    [Partial Fulfillment of the Requirements]
    linebreak()
    [For the Degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("academic_unit")){v(28pt);get("academic_unit")}
    if has(get("graduation")){v(84pt);get("graduation")}
  }
  if full{
    pagebreak(weak:true)
    [#metadata(none)<gvsu-approval>]
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(center,strong[#type-name Approval Form])
      v(lead)
      [The signatories of the committee #if doc{[members ]}below indicate that they have read and approved the #lower(type-name) #if has(name){[of #name ]}in partial fulfillment of the requirements for the degree#if has(get("degree_name")){[ of #get("degree_name")]}.]
      if not meta.is_blind{
        let members=if committee.len()>0{committee}else{if doc{("","","","")}else{("","","")}}
        for (i,member) in members.enumerate(){
          sign-line(grid(columns:(1fr,auto),column-gutter:18pt,
            if i==0{[#member#if has(member){[, ]}#type-name committee chair]}else{[#member#if has(member){[, ]}Committee member]},
            [Date]
          ))
        }
        v(24pt)
        grid(columns:(1fr,1fr),column-gutter:.45in,align:(center+top,center+top),
          [
            Accepted and approved on behalf of the
            #linebreak()
            #get("academic_college")
            #sign-line([Dean of the College],space:36pt)
            #sign-line([Date],space:24pt)
          ],
          [
            Accepted and approved on behalf of the
            #linebreak()
            Graduate Faculty
            #sign-line([The Graduate School],space:36pt)
            #sign-line([Date],space:24pt)
          ]
        )
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio,footer-descent:21pt)
    counter(page).update(3)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong(upper(it.body))))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"))}
    if has(at("preface")){major([Preface],at("preface"))}
    if has(at("abstract")){major([Abstract],at("abstract"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      context{
        for (anchor,n) in ((<gvsu-title>,[Title Page]),(<gvsu-approval>,[Approval Page])){
          let a=query(anchor).first(default:none)
          if a!=none{link(a.location(),[#n #box(width:1fr,repeat([.],gap:.07em)) #counter(page).at(a.location()).first()]);parbreak()}
        }
      }
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) – ]}
        else{[Chapter #counter(heading).at(e.element.location()).first() – ]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.25in)
    })
    for (k,n) in ((table,[List of Tables]),(image,[List of Figures])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([Key to Symbols],at("symbols"))}
    if has(at("abbreviations")){major([Abbreviations],at("abbreviations"))}
    pagebreak(weak:true)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
      CHAPTER #context counter(heading).display("1") – #upper(it.body)
    ]))
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    show heading.where(level:4):it=>underline(it)
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(size:12pt)
    show quote.where(block:true):set block(inset:(left:.5in))
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("endnotes")){major([Endnotes],at("endnotes"))}
    if has(at("bibliography")){
      major(reference-title,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
        APPENDIX #context counter(heading).display("A") – #upper(it.body)
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if not meta.is_blind and has(at("vita")){major([Vita/Biosketch],at("vita"))}
  }
}
