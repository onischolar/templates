#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctoral{"Dissertation"}else{"Thesis"}
  let previous=if named{get("prior_degrees").split(regex(";\\s*")).filter(has)}else{()}
  let degree=get("degree")
  let date=get("graduation")
  let year=if has(date){date.split(" ").last()}else{""}
  let advisor=if named{get("advisor")}else{""}
  let signed=get("output_mode",default:"etd")=="signature"
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let full=("abstract","acknowledgements","dedication","preface","abbreviations","symbols","glossary","introduction","body","conclusion","endnotes","appendix","index","biography").any(present) or bib
  let jump()=pagebreak(weak:true)
  let folio(f)=context counter(page).display(f)
  let leading=15.6pt
  let single=1.8pt
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,align(if it.level==1{center}else{left},it))
  let heading-title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,x)
  if not signed and present("abstract"){
    heading-title([ABSTRACT])
    src("abstract")
    jump()
  }
  align(center,{
    set text(font:latin-sans,weight:"regular")
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    let part(c)=block(width:100%,above:0pt,below:0pt,c)
    v(82pt)
    if has(meta.title){part(upper(meta.title))}
    if has(author){
      v(57pt)
      part([by])
      v(15.6pt)
      part(author)
    }
    if previous.len()>0{
      v(43.2pt)
      for (i,m) in previous.enumerate(){if i>0{v(single)};part(m)}
    }
    v(if previous.len()>=2{57pt}else if previous.len()==1{70.8pt}else{43.2pt})
    part(kind)
    v(single)
    part([Submitted in partial fulfillment of the requirements for the degree of])
    if has(degree){v(single);part(degree)}
    v(70.8pt)
    part([Syracuse University])
    if has(date){v(single);part(date)}
    if signed and has(advisor){
      v(62pt)
      align(right,block(width:3.65in,{
        grid(columns:(auto,1fr),column-gutter:6pt,row-gutter:single,align:left,
          [Approved:],line(length:100%,stroke:.6pt),
          [],advisor)
        v(29.4pt)
        grid(columns:(auto,1fr),column-gutter:6pt,align:left,[Date:],line(length:100%,stroke:.6pt))
      }))
    }
  })
  if not signed and full{
    jump()
    align(center,{
      set text(font:latin-serif,size:13pt)
      set par(leading:1.95pt,spacing:1.95pt,first-line-indent:0pt)
      v(258pt)
      [Copyright © #author #year]
      parbreak()
      [All Rights Reserved]
    })
    set page(numbering:"i",footer:align(center,folio("i")),footer-descent:8pt)
    jump()
    let front(k,x,listed:true)=if present(k){heading-title(x,listed:listed);src(k);jump()}
    if named{
      front("acknowledgements",[ACKNOWLEDGMENTS])
      front("dedication",[DEDICATION])
      front("preface",[PREFACE])
    }
    let list-contents(sel)={
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      outline(title:none,target:sel,depth:5,indent:24pt)
    }
    let list(x,sel)=context if query(sel).len()>0{
      heading-title(x,listed:true)
      list-contents(sel)
      jump()
    }
    if ("introduction","body","conclusion","appendix","endnotes","biography","index").any(present) or bib{
      heading-title([TABLE OF CONTENTS])
      list-contents(heading.where(outlined:true))
      jump()
    }
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    front("glossary",[GLOSSARY])
    if ("introduction","body","conclusion","appendix","endnotes","biography","index").any(present) or bib{
      set page(numbering:"1",header:align(right,folio("1")),header-ascent:18pt,footer:none)
      counter(page).update(1)
      jump()
      set table(align:left+top)
      show table.cell:set par(leading:leading,spacing:leading,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set text(size:10pt)
        set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
        it
      }
      show quote.where(block:true):it=>pad(left:36pt,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      })
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
      counter(heading).update(0)
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
        src("introduction")
        jump()
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        jump()
        if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
        src("conclusion")
      }
      if present("endnotes"){jump();heading-title([ENDNOTES],listed:true);src("endnotes")}
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
      if bib{
        jump()
        heading-title([REFERENCES],listed:true)
        render-bib(b,size:12pt,leading:leading,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("index"){jump();heading-title([INDEX],listed:true);src("index")}
      if named and present("biography"){jump();heading-title([VITA],listed:true);src("biography")}
    }
  }
}
