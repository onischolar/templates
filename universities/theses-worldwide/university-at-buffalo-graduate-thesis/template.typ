#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let next()=pagebreak(weak:true)
  let names=if not meta.is_blind{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let word=get("front_order",default:"online")=="word"
  let folio-location=get("folio",default:"bottom-center")
  let size=12pt
  let line=27.6pt
  let leading=line - size
  let single=1.8pt
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("dedication","acknowledgements","abstract","public-abstract","abbreviations","symbols","glossary","introduction","body","conclusion","appendix","endnotes").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let appendix-count=seq(src("appendix")).filter(major).len()
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-sans,size:size,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(if folio-location=="bottom-center"{center}else{right},counter(page).display(fmt))
  let header(fmt)=if folio-location=="top-right"{folio(fmt)}else{none}
  let footer(fmt)=if folio-location=="top-right"{none}else{folio(fmt)}
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,{
      show heading:it=>block(width:100%,sticky:true,{
        set text(size:14pt,weight:"regular")
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        align(center,it)
      })
      if has(meta.title){heading(level:1,outlined:false,numbering:none,meta.title)}
      v(1fr)
      if has(author){
        compact([by])
        v(leading)
        compact(author)
      }
      if has(get("defense_date")){v(leading);compact(get("defense_date"))}
      v(1.2fr)
      compact({
        if doctor{[A dissertation submitted to the]}else{[A thesis submitted to the]}
        linebreak()
        [faculty of the Graduate School of]
        linebreak()
        [the University at Buffalo, The State University of New York]
        linebreak()
        [in partial fulfillment of the requirements for the]
        linebreak()
        [degree of]
        if has(get("degree")){v(12pt);get("degree")}
        if has(get("department")){linebreak();get("department")}
      })
      v(3fr)
    })
  })
  set heading(offset:1)
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set text(size:size,weight:if it.level in (3,4){"bold"}else{"regular"})
    set par(leading:single,spacing:single,first-line-indent:0pt)
    if it.level==2{align(center,it)}
    else if it.level==4{pad(left:36pt,it)}
    else{align(left,it)}
  })
  let title(x,listed:false)=heading(level:2,numbering:none,outlined:listed,x)
  let front(k,x,listed:true)=if present(k){title(x,listed:listed);src(k);next()}
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,indent:18pt)
    }
    next()
  }
  if content{
    set page(numbering:"i",header:header("i"),footer:footer("i"),header-ascent:8pt,footer-descent:8pt)
    counter(page).update(2)
    next()
    v(1fr)
    align(center,compact({
      [Copyright]
      if has(author){linebreak();author}
      if has(get("conferral_year")){linebreak();get("conferral_year")}
      linebreak()
      [All Rights Reserved]
    }))
    next()
    if not meta.is_blind and present("dedication"){
      heading(level:2,numbering:none,outlined:true,[Dedication])
      // Dedication is unheaded in the Word sample; keep the semantic TOC entry without omitting content.
      compact(src("dedication"))
      next()
    }
    if not meta.is_blind{front("acknowledgements",[Acknowledgments])}
    if word{
      front("abstract",[Abstract])
      front("public-abstract",[Public Abstract])
    }
    if ("introduction","body","conclusion","appendix","abstract","public-abstract").any(present) or b{
      title([Table of Contents])
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        show outline.entry:set block(above:leading)
        outline(title:none,target:heading.where(outlined:true),depth:6,indent:18pt)
      }
      next()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    if appendix-count>1{list([List of Appendices],heading.where(level:2,supplement:[Appendix],outlined:true))}
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    if not word{
      front("abstract",[Abstract])
      front("public-abstract",[Public Abstract])
    }
    set page(numbering:"1",header:header("1"),footer:footer("1"),header-ascent:8pt,footer-descent:8pt)
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    let numbered=get("chapter_style",default:"plain")=="numbered"
    set heading(numbering:if numbered{(..n)=>numbering("1.1",..n.pos().slice(1))}else{none},supplement:[Chapter])
    counter(heading).update(0)
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(depth:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(depth:1)[Conclusion]}
      src("conclusion")
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>{
        let a=n.pos().slice(1)
        if a.len()==1{[Appendix #numbering("A",a.first())]}else{numbering("A.1",..a)}
      },supplement:[Appendix])
      if not seq(src("appendix")).any(major){heading(depth:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if present("endnotes"){next();title([Endnotes],listed:true);src("endnotes")}
    if b{
      next()
      title(get("bib_title",default:"References"),listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
  }
}
