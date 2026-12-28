#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let kind=if doc{"dissertation"}else{"thesis"}
  let font=if get("body_font",d:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let sz=int(get("body_size",d:"12"))*1pt
  let lead=sz*1.3
  let single=.15*sz
  let covers=false
  let chfmt=get("chapter_format",d:"I")
  let chair=get("chair")
  let committee=get("committee").split("\n").filter(n=>n!="")
  let loc=get("page_position",d:"bottom-center")
  let omit=get("page_style",d:"all")=="omit"
  let sn=false
  let copyright=has(get("copyright_year")) and has(name)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<uccs-body-start>).first(default:none)}else{query(<uccs-front-start>).first(default:none)}
    let hides=query(<uccs-hide-number>).any(h=>h.location().page()==here().page())
    if start!=none and not (omit and hides){
      let n=text(size:sz,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2}))
      if loc=="bottom-center"{align(center,move(dx:-.25in,n))}else{align(right,n)}
    }
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    v(50pt)
    upper(meta.title)
    if has(name){
      v(18pt)
      [by]
      linebreak()
      upper(name)
    }
    for n in get("prior_degrees").split("\n").filter(n=>n!=""){linebreak();n}
    v(1fr)
    [A #kind submitted to the Graduate Faculty of the]
    linebreak()
    [University of Colorado Colorado Springs]
    linebreak()
    [in partial fulfillment of the]
    linebreak()
    [requirements for the degree of]
    if has(get("degree_name")){linebreak();get("degree_name")}
    if has(get("program")){linebreak();get("program")}
    if has(get("graduation")){linebreak();get("graduation").split(" ").last()}
    v(47pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix")) or copyright{
    pagebreak(weak:true)
    if copyright{
      align(center+bottom,[© #get("copyright_year") #linebreak() #upper(name) #linebreak() ALL RIGHTS RESERVED])
      pagebreak(weak:true)
    }
    set page(numbering:"i",header:if loc=="top-right"{foot("i")}else{none},footer:if loc!="top-right"{foot("i")}else{none},footer-descent:21pt,header-ascent:29pt)
    counter(page).update(2)
    [#metadata(none) <uccs-front-start>]
    [#metadata(none) <uccs-hide-number>]
    align(center+horizon,{
      [This #kind #if has(get("degree_name")){[for the #get("degree_name") degree]} by]
      linebreak()
      name
      linebreak()
      [has been approved for the]
      if has(get("program")){linebreak();get("program")}
      linebreak()
      [by]
      v(26pt)
      if has(chair){[ #chair, Chair]}
      for n in committee{v(12pt);n}
      v(28pt)
      align(right,[Date #get("submission_date")])
    })
    pagebreak(weak:true)
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      if n in ([ABSTRACT],[DEDICATION],[ACKNOWLEDGEMENTS],[TABLE OF CONTENTS]){[#metadata(none) <uccs-hide-number>]}
      {
        show heading:set text(weight:"bold",size:sz)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:get("body_justify",d:"left")=="justify")
    if has(at("abstract")){
      [#metadata(none) <uccs-hide-number>]
      {
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        let an=if has(get("candidate_sort")){get("candidate_sort")}else{
          let parts=name.split(" ")
          if parts.len()>1{parts.last()+", "+parts.slice(0,-1).join(" ")}else{name}
        }
        if has(an){[#an #if has(get("degree_short")){[(#get("degree_short"))]}]}
        parbreak()
        meta.title
        if has(chair){parbreak();[Thesis directed by #get("advisor_title") #chair]}
      }
      v(lead)
      major([ABSTRACT],at("abstract"),newpage:false,outlined:false)
    }
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"),outlined:false)}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"),outlined:false)}
    major([TABLE OF CONTENTS],{
      {set par(first-line-indent:0pt);[CHAPTER]}
      parbreak()
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[#numbering(chfmt,counter(heading).at(e.element.location()).first()). ]}
        else{e.prefix()},
        [#if e.level==1 and e.element.numbering!=none and e.element.supplement!=[Appendix]{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:sz)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          },outlined:false)
        }
      }
    }
    if has(at("symbols")) or has(at("abbreviations")) or has(at("glossary")){
      major([LIST OF ABBREVIATIONS],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        set table(stroke:none,align:left+top,inset:(x:6pt,y:6.9pt))
        show table:set block(width:100%)
        for k in ("symbols","abbreviations","glossary"){if has(at(k)){at(k);parbreak()}}
      },outlined:false)
    }
    pagebreak(weak:true)
    set page(numbering:"1",header:if loc=="top-right"{foot("1")}else{none},footer:if loc!="top-right"{foot("1")}else{none})
    counter(page).update(1)
    [#metadata(none) <uccs-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:get("body_justify",d:"left")=="justify")
    set heading(numbering:if sn{"I.1"}else{none})
    show heading:set text(size:sz,weight:"bold")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:chfmt)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      #metadata(none) <uccs-hide-number>
      CHAPTER #context counter(heading).display(chfmt) #linebreak() #upper(it.body)
    ]))
    show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,text(weight:"regular",underline(it.body))))
    show heading.where(level:4):it=>strong[#it.body. ]
    show heading.where(level:5):it=>text(weight:"regular",underline[#it.body. ])
    show heading.where(level:6):it=>text(weight:"regular",emph[#it.body. ])
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",d:"bottom")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table or get("figure_caption",d:"bottom")=="top",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[#it.supplement #context it.counter.display(it.numbering): #it.body])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(4,5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      set par(first-line-indent:(amount:.5in,all:true),leading:single,spacing:single)
      counter(heading).update(0)
      set heading(numbering:if sn{"A.1"}else{none})
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>{
        let title=align(center,[APPENDIX #context counter(heading).display("A") #linebreak() #it.body])
        if covers{align(center+horizon,title);pagebreak(weak:true)}
        else{block(width:100%,above:0pt,below:lead,sticky:true,title)}
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in seq(oni-run-in-headings(at("appendix"),levels:(4,5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
