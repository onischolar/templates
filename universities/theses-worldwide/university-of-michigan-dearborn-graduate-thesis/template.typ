#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"dissertation"}else{"thesis"}
  let fonts=if get("font_name")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let lead=if get("spacing")=="one_half"{8.7pt}else{15.6pt}
  let single=1.8pt
  let per-chapter=get("numbering_scheme",d:"chapter")=="chapter"
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or has(at("preface"))
    or has(at("abbreviations"))
    or has(at("symbols"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=app-nodes.filter(is-top).len()
  let committee=get("committee").split("\n").filter(x=>x!="")
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:fonts,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  v(1in)
  align(center,{
    meta.title
    if has(name){parbreak();[by];parbreak();name}
    v(42pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [A #type-name submitted in partial fulfillment]
      linebreak()
      [of the requirements for the degree of]
      if has(get("degree_name")){linebreak();get("degree_name")}
      if has(get("program")){linebreak();[(#get("program"))]}
      linebreak()
      [in The University of Michigan-Dearborn]
      if has(get("graduation_year")){linebreak();get("graduation_year")}
    }
  })
  if not meta.is_blind and committee.len()>0{
    v(36pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if doc{[Doctoral Committee:]}else{[Master’s Thesis Committee:]}
      for member in committee{
        parbreak()
        pad(left:.5in,member)
      }
    }
  }
  if full{
    if has(at("frontispiece")){pagebreak(weak:true);align(center+horizon,at("frontispiece"))}
    pagebreak(weak:true)
    align(center+horizon,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if has(name){name}
      if not meta.is_blind and has(get("email")){parbreak();get("email")}
      if not meta.is_blind and has(get("orcid")){parbreak();[ORCID iD: #link("https://orcid.org/"+get("orcid"),underline(text(fill:blue,get("orcid"))))]}
      if not meta.is_blind and has(get("copyright_year")){v(28pt);[© #name #get("copyright_year")]}
    })
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:21pt)
    counter(page).update(2)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      v(1in)
      {
        show heading:set text(size:14pt,weight:"bold")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong(it.body)))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"))}
    if has(at("preface")){major([Preface],at("preface"))}
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:e=>block(above:if e.level==1{8pt}else{0pt},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()) ]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first() ]}
        else{[#e.prefix()]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[List of Tables]),(image,[List of Figures])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>1{major(n,{set par(first-line-indent:0pt,leading:single,spacing:single);outline(title:none,target:target)})}
      }
    }
    if app-count>1{major([List of Appendices],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      outline(title:none,target:heading.where(level:1,supplement:[Appendix]))
    })}
    if has(at("abbreviations")){major([List of Abbreviations],at("abbreviations"))}
    if has(at("symbols")){major([List of Symbols],at("symbols"))}
    if has(at("abstract")){major([Abstract],at("abstract"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:21pt)
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #if per-chapter and counter(heading).get().first()>0{[#counter(heading).get().first().]}#counter(figure.where(kind:table)).display("1") (continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead+4pt,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:14pt,weight:"bold")[
      Chapter #context counter(heading).display("1") #it.body
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:6):set text(size:12pt,weight:"regular")
    set figure(numbering:if per-chapter{n=>[#if counter(heading).get().first()>0{[#counter(heading).get().first().]}#n]}else{"1"},gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    set math.equation(numbering:if per-chapter{n=>[(#if counter(heading).get().first()>0{[#counter(heading).get().first().]}#n)]}else{"(1)"})
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show table:set text(size:10pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    show link:it=>if repr(it.dest).starts-with("\"http"){underline(text(fill:blue,it))}else{it}
    let reset-objects()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    counter(heading).update(0)
    if has(at("body")){
      let nodes=seq(at("body"))
      if not nodes.any(is-top){v(1in)}
      for node in nodes{
        if is-top(node){
          pagebreak(weak:true)
          v(1in)
          if per-chapter{reset-objects()}
        }
        node
      }
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(size:14pt,weight:"bold")[
        Appendix #context counter(heading).display("A") #it.body
      ]))
      show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
        context pad(bottom:4pt,align(left,[Table #if per-chapter{[#numbering("A",counter(heading).get().first()).]}#counter(figure.where(kind:table)).display("1") (continued)]))
      })
      set figure(numbering:if per-chapter{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      set math.equation(numbering:if per-chapter{n=>[(#numbering("A",counter(heading).get().first()).#n)]}else{"(1)"})
      if not app-nodes.any(is-top){
        v(1in)
        if per-chapter{reset-objects()}
        heading(level:1,[Supplementary Material])
      }
      for node in app-nodes{
        if is-top(node){
          pagebreak(weak:true)
          v(1in)
          if per-chapter{reset-objects()}
        }
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
  }
}
