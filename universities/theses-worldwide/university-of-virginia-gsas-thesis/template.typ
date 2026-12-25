#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let value=meta.at(k,default:default)
    if has(value){value}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctorate=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctorate{"Dissertation"}else{"Thesis"}
  let degree=get("degree")
  let department=get("department")
  let year=get("year")
  let month=get("month",default:"May")
  let hometown=if named{get("hometown")}else{""}
  let prior=if named{get("prior_degrees").split(regex(";\\s*")).filter(has)}else{()}
  let chair=if named{get("chair")}else{""}
  let members=if named{get("members").split(regex(";\\s*")).filter(has)}else{()}
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("dedication","abbreviations","symbols","glossary","acknowledgements","abstract","preface","introduction","body","conclusion","endnotes","appendix").any(present) or b
  let leading=if get("spacing",default:"double")=="single"{1.8pt}else if get("spacing")=="one-half"{8.7pt}else{15.6pt}
  let single=1.8pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,lang:meta.at("lang",default:"en-US").split("-").first(),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,compact({
    align(center,{
      if has(meta.title){text(weight:"bold",meta.title)}
      v(72pt)
      if has(author){author}
      if has(hometown){linebreak();hometown}
      if prior.len()>0{
        v(24pt)
        for (i,p) in prior.enumerate(){if i>0{linebreak()};p}
      }
      v(54pt)
      [A #kind presented to the Graduate Faculty]
      linebreak()
      [of the University of Virginia in Candidacy for the Degree of]
      if has(degree){linebreak();degree}
      if has(department){v(18pt);department}
      v(54pt)
      [University of Virginia]
      if has(year){linebreak();[#month #year]}
    })
    if has(chair) or members.len()>0{
      v(54pt)
      block(width:100%,inset:(left:252pt),{
        if has(chair){[#chair, Chair]}
        for (i,name) in members.enumerate(){
          if i>0 or has(chair){linebreak()}
          name
        }
      })
    }
  }))
  show heading:set text(size:12pt)
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    set text(weight:if it.level<=3{"bold"}else{"regular"},style:if it.level>=4{"italic"}else{"normal"})
    if it.level<=2{align(center,if it.level==1{upper(it)}else{it})}
    else if it.level>=5{pad(left:36pt,it)}
    else{it}
  })
  let heading-page(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:true)=if present(k){heading-page(x,listed:listed);src(k);next()}
  let listing(sel)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(right,[Page])
    v(leading)
    show outline.entry:set block(above:14pt)
    show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{upper(it)}else{it}
    outline(title:none,target:sel,depth:3,indent:12pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    heading-page(x,listed:true)
    listing(sel)
    next()
  }
  if content{
    set page(numbering:"i",header:folio("i"),header-ascent:25pt,footer:none)
    counter(page).update(2)
    next()
    if named and (has(year) or has(author)){
      align(center,compact(if has(year) and has(author){[Copyright © #year, #author]}else{[Copyright © #year #author]}))
      next()
    }
    if named{front("dedication",[DEDICATION],listed:false)}
    if ("body","introduction","conclusion","appendix","abstract").any(present) or b{
      heading-page([TABLE OF CONTENTS])
      listing(heading.where(outlined:true))
      next()
    }
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    front("abbreviations",[NOMENCLATURE])
    front("symbols",[LIST OF SYMBOLS])
    front("glossary",[GLOSSARY])
    if named{front("acknowledgements",[ACKNOWLEDGMENTS])}
    front("abstract",[ABSTRACT])
    front("preface",[PREFACE])
    set page(numbering:"1",header:folio("1"),header-ascent:25pt,footer:none)
    counter(page).update(1)
    next()
    set table(align:left+top,stroke:.5pt)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:leading,below:leading)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show footnote.entry:it=>compact(it)
    show quote.where(block:true):it=>pad(left:36pt,compact(it))
    set heading(numbering:(..n)=>if n.pos().len()==1{[CHAPTER #n.pos().first().]}else{none},supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none,supplement:none)
    show heading.where(level:3):set heading(numbering:none,supplement:none)
    show heading.where(level:4):set heading(numbering:none,outlined:false,supplement:none)
    show heading.where(level:5):set heading(numbering:none,outlined:false,supplement:none)
    show figure.where(kind:table):set figure(numbering:n=>[#calc.max(1,counter(heading).get().first())-#n])
    show figure.where(kind:image):set figure(numbering:n=>[#calc.max(1,counter(heading).get().first())-#n])
    set math.equation(numbering:n=>[(#calc.max(1,counter(heading).get().first())-#n)])
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("endnotes"){next();heading-page([ENDNOTES],listed:true);src("endnotes")}
    if b{
      next()
      heading-page(get("bib_title",default:"REFERENCES"),listed:true)
      render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      let multi=seq(src("appendix")).filter(major).len()>1
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{if multi{[APPENDIX #numbering("A",n.pos().first()).]}else{[APPENDIX.]}}else{none},supplement:[Appendix])
      show figure.where(kind:table):set figure(numbering:n=>if multi{[#numbering("A",calc.max(1,counter(heading).get().first()))-#n]}else{[A-#n]})
      show figure.where(kind:image):set figure(numbering:n=>if multi{[#numbering("A",calc.max(1,counter(heading).get().first()))-#n]}else{[A-#n]})
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))-#n)])
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
  }
}
