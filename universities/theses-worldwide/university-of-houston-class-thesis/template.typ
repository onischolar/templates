#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let value(k,default:"")={
    let v=meta.at(k,default:default)
    if has(v){v}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major-heading(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=value("degree_type",default:"doctoral")=="doctoral"
  let work=if doctor{"dissertation"}else{"thesis"}
  let department=value("department")
  let degree=value("degree")
  let major=value("major")
  let chair=if named{value("chair")}else{""}
  let cochair=if named{value("cochair")}else{""}
  let members=if named{value("members").split(regex(";\\s*")).filter(has)}else{()}
  let year=value("year")
  let month=value("month",default:"May")
  let single=1.8pt
  let leading=if value("spacing")=="one-half"{8.7pt}else{15.6pt}
  let top-folio=value("body_folio",default:"bottom")=="top"
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let any-content=("dedication","epigraph","acknowledgements","abstract","abbreviations","symbols","glossary","introduction","body","conclusion","endnotes","appendix").any(present) or b
  let jump()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,fill:black,size:12pt,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio(f)=context align(center,counter(page).display(f))
  set page(paper:"us-letter",margin:(top:1in,left:1in,right:1in,bottom:100pt),numbering:"i",footer:folio("i"),footer-descent:8pt)
  align(center,compact({
    v(27pt)
    if has(meta.title){meta.title}
    if has(author){v(27pt);[by];linebreak();author}
    v(55pt)
    if has(department){[A #work submitted to the #department,]}else{[A #work submitted to the]}
    v(13.8pt)
    [College of Liberal Arts and Social Sciences]
    v(13.8pt)
    [in partial fulfillment of the requirements for the degree of]
    if has(degree){v(27.6pt);degree}
    if has(major){v(13.8pt);[in];v(13.8pt);major}
    if has(chair) or has(cochair) or members.len()>0{
      v(41.4pt)
      if has(chair){[Chair of Committee: #chair]}
      if has(cochair){if has(chair){v(13.8pt)};[Co-Chair: #cochair]}
      for (i,m) in members.enumerate(){
        if i>0 or has(chair) or has(cochair){v(13.8pt)}
        if i+int(has(chair))+int(has(cochair)) < 4{[Committee Member: #m]}else{m}
      }
    }
    v(27.6pt)
    [University of Houston]
    if has(year){linebreak();[#month #year]}
  }))
  show heading:set text(size:12pt)
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    set text(weight:if it.level<=2{"bold"}else{"regular"},style:if it.level==3{"italic"}else{"normal"})
    align(if it.level==1{center}else{left},it)
  })
  let head(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:true)=if present(k){head(x,listed:listed);src(k);jump()}
  let contents(sel)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:set block(above:single)
    outline(title:none,target:sel,depth:3,indent:18pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    head(x,listed:true)
    contents(sel)
    jump()
  }
  if any-content{
    jump()
    if named and (has(author) or has(year)){
      align(center+horizon,compact(if has(author) and has(year){[Copyright © #year, #author]}else{[Copyright © #year #author]}))
      jump()
    }
    if named and present("dedication") and (not present("epigraph") or value("front_note",default:"dedication")=="dedication"){
      front("dedication",[Dedication],listed:false)
    }else if named and present("epigraph"){
      front("epigraph",[Epigraph],listed:false)
    }
    if named{front("acknowledgements",[Acknowledgments])}
    front("abstract",[Abstract])
    if ("body","introduction","conclusion","appendix","abstract").any(present) or b{
      head([Table of Contents])
      contents(heading.where(outlined:true))
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    set page(margin:if top-folio{1in}else{(top:1in,left:1in,right:1in,bottom:100pt)},numbering:"1",header:if top-folio{folio("1")}else{none},header-ascent:25pt,footer:if top-folio{none}else{folio("1")},footer-descent:8pt)
    counter(page).update(1)
    jump()
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>pad(left:36pt,compact(it))
    show footnote.entry:it=>compact(it)
    let chapters(c)=for x in seq(c){if major-heading(x){jump()};x}
    set heading(numbering:(..n)=>if n.pos().len()==1{[Chapter #n.pos().first():]}else{numbering("1.1",..n.pos())},supplement:[Chapter])
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    set math.equation(numbering:"(1)")
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major-heading){heading(level:1)[Introduction]}
      src("introduction")
      jump()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      jump()
      if not seq(src("conclusion")).any(major-heading){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if present("endnotes"){jump();head([Endnotes],listed:true);src("endnotes")}
    if b{
      jump()
      head(value("bib_title",default:"References"),listed:true)
      render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()):]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
      show figure.where(kind:table):set figure(outlined:false,numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
      show figure.where(kind:image):set figure(outlined:false,numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
      show heading.where(level:1):it=>{
        if it.numbering!=none{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        it
      }
      if not seq(src("appendix")).any(major-heading){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
  }
}
