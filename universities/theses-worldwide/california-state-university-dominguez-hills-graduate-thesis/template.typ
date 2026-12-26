#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let val(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none {d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(a=>a not in (none,""))}
  let author=names.join(linebreak())
  let title=val("title")
  let committee=if meta.is_blind{()}else{str(val("committee")).split("\n").filter(x=>x!="")}
  let typ=val("document_kind",d:"thesis")
  let kind=if typ=="project"{[Project]}else if typ=="dissertation"{[Dissertation]}else{[Thesis]}
  let content-present=("body","abstract","acknowledgements","bibliography","appendix","dedication","preface","copyright","vita").any(has)
  set document(title:if title in ("",[],none){[Graduate Thesis]}else{title},author:names)
  show: oni-academic-defaults
  let lead=15.6pt
  let single=1.8pt
  let folio(fmt)=context counter(page).display(fmt)
  let appendix-items(c)=if c.has("children"){c.children.map(appendix-items).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-count=if has("appendix"){appendix-items(s("appendix")).filter(is-top).len()}else{0}
  let appendix-name(c)={
    let parts=c.at("children",default:(c,))
    if parts.len()>=2 and parts.first().func()==text and lower(parts.first().text)=="appendix" and parts.at(1)==[:]{parts.slice(if parts.len()>2 and parts.at(2)==[ ]{3}else{2}).join()}
    else if c.func()==text and c.has("text"){text(c.text.replace(regex("(?i)^appendix( [a-z])?:\\s*"),""))}
    else{c}
  }
  set table(align:left+top)
  show table:set par(leading:single,spacing:single,justify:false,first-line-indent:0pt)
  show figure.caption:set par(leading:single,spacing:single,justify:false,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:single,spacing:single)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"regular")

  let apa=val("heading_style",d:"university")=="apa"
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:(amount:.5in,all:true))
  let centered(c)=block(width:100%,align(center,c))
  let divider()=centered(line(length:.6in,stroke:.5pt))
  {
    set par(first-line-indent:0pt,leading:lead,spacing:0pt)
    v(1fr)
    centered(upper(title))
    v(1fr)
    divider()
    v(1fr)
    centered([A #kind Presented to the Faculty of California State University, Dominguez Hills])
    v(1fr)
    divider()
    v(1fr)
    centered([In Partial Fulfillment of the Requirements for the Degree])
    if val("degree_name")!=""{centered(val("degree_name"))}
    if val("programme")!=""{centered([in #val("programme")])}
    v(1fr)
    divider()
    v(1fr)
    if names.len()>0 {centered([by]);centered(author)}
    if val("graduation")!="" {centered(val("graduation"))}
    v(1fr)
  }
  if content-present{
    if title not in ("",[],none) or names.len()>0 or committee.len()>0{
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      block(width:100%,upper(title))
      if names.len()>0 {block(width:100%,upper(author))}
      if committee.len()>0{
        v(1fr)
        align(right,block(width:50%,align(left,{
          for m in committee {block(width:100%,m);v(lead)}
        })))
      }
      v(1fr)
    }
    if has("copyright") or val("copyright_year")!=""{
      pagebreak(weak:true)
      v(1fr)
      centered(if has("copyright"){s("copyright")}else{[© #val("copyright_year") #names.join(", ")]})
      v(1fr)
    }
    if has("dedication") and not meta.is_blind{
      pagebreak(weak:true)
      v(1fr);centered(s("dedication"));v(1fr)
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:align(center,folio("i")),footer-descent:33.333%)
    let major(l,c,listed:true)={
      {
        show heading:it=>block(width:100%,above:0pt,below:2*lead+12pt,sticky:true,align(center,it.body))
        heading(numbering:none,outlined:listed,l)
      }
      c
      pagebreak(weak:true)
    }
    if has("acknowledgements") and not meta.is_blind {major([ACKNOWLEDGMENTS],s("acknowledgements"))}
    if has("preface"){major([PREFACE],s("preface"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:if e.level==1{lead}else{0pt},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix] and e.level==1{
          [APPENDIX#if e.element.numbering!=none{[ #numbering("A",counter(heading).at(e.element.location()).first())]}: ]
        }else if e.element.numbering!=none and e.level==1{[#e.prefix(). ]}else{[]},
        [#if e.element.supplement==[Appendix] and e.level==1{upper(appendix-name(e.body()))}else if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.06em)) #e.page()]
      )))
      outline(title:none,depth:int(val("toc_depth",d:"2")),indent:.5in)
    },listed:false)
    for (kk,ll) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context if query(figure.where(kind:kk,outlined:true)).len()>0{
        major(ll,{
          set par(first-line-indent:0pt,leading:single,spacing:single)
          show outline.entry:e=>block(above:lead,link(e.element.location(),e.indented([#numbering("1",counter(figure.where(kind:kk)).at(e.element.location()).first()). ],[#e.body() #box(width:1fr,repeat([.],gap:.06em)) #e.page()])))
          outline(title:none,target:figure.where(kind:kk,outlined:true))
        })
      }
    }
    if has("symbols"){major([LIST OF SYMBOLS],s("symbols"))}
    if has("abstract"){
      set page(numbering:"i",footer:none)
      major([ABSTRACT],s("abstract"))
    }
    set page(numbering:"1",header:align(right,folio("1")),footer:none,header-ascent:33.333%)
    counter(page).update(1)
    set heading(numbering:"1")
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        pagebreak(weak:true)
        block(width:100%,above:0pt,below:25.8pt,sticky:true,align(center,stack(
          spacing:29.4pt,
          [CHAPTER #counter(heading).display("1")],
          block(width:4in,{set par(leading:single,spacing:single,first-line-indent:0pt);align(center,upper(it.body))}),
        )))
      }else{block(width:100%,sticky:true,above:0pt,below:2*lead+12pt,align(center,it.body))}
    }
    show heading.where(level:2):it=>block(width:100%,above:29.4pt,below:lead,sticky:true,align(center,block(width:4in,align(center,if apa{strong(it.body)}else{it.body}))))
    show heading.where(level:3):it=>block(width:100%,above:lead+12pt,below:lead,sticky:true,if apa{strong(it.body)}else{underline(it.body)})
    show heading.where(level:4):it=>if apa{strong(it.body)+[. ]}else{underline(it.body)+[. ]}
    show heading.where(level:5):it=>if apa{strong(emph(it.body))+[. ]}else{block(width:100%,above:lead+12pt,below:lead,sticky:true,emph(it.body))}
    show heading.where(level:6):it=>block(width:100%,above:lead+12pt,below:lead,sticky:true,emph(it.body))
    show figure:set block(above:2*lead+12pt,below:2*lead+12pt)
    if has("body"){oni-run-in-headings(s("body"),levels:if apa{(4,5)}else{(4,)})}
    if has("endnotes"){
      pagebreak(weak:true)
      heading(numbering:none,[ENDNOTES])
      s("endnotes")
    }
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,upper(val("reference_title",d:"REFERENCES")))
      render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:lead,hanging-indent:.5in)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if app-count<=1{none}else{"A"},supplement:[Appendix])
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,block(width:4in,align(center,[APPENDIX#if it.numbering!=none{[ #counter(heading).display("A")]}: #upper(appendix-name(it.body))]))))
      }
      show figure:set figure(outlined:false)
      set figure(numbering:n=>if app-count<=1{[A#n]}else{[#numbering("A",counter(heading).get().first())#n]})
      s("appendix")
    }
  }
}
